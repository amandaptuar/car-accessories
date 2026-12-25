import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.1';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

async function hmacSha256Hex(secret: string, message: string): Promise<string> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey('raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(message));
  return Array.from(new Uint8Array(sig))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

function constantTimeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) {
    diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  }
  return diff === 0;
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const razorpayKeyId = Deno.env.get('RAZORPAY_KEY_ID');
    const razorpayKeySecret = Deno.env.get('RAZORPAY_KEY_SECRET');

    if (!razorpayKeyId || !razorpayKeySecret) {
      return new Response(JSON.stringify({ error: 'Razorpay credentials not configured' }), {
        status: 503,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const userClient = createClient(supabaseUrl, Deno.env.get('SUPABASE_ANON_KEY')!, {
      global: { headers: { Authorization: authHeader } },
    });
    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    const { data: authData } = await userClient.auth.getUser();
    if (!authData.user) {
      return new Response(JSON.stringify({ error: 'Invalid session' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { order_id, razorpay_order_id, razorpay_payment_id, razorpay_signature, status } = await req.json();
    if (!order_id) {
      return new Response(JSON.stringify({ error: 'order_id is required' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: paymentRow } = await adminClient
      .from('payments')
      .select('*, orders!inner(id, user_id, order_number, total_amount, payment_status)')
      .eq('order_id', order_id)
      .single();

    if (!paymentRow || paymentRow.orders.user_id !== authData.user.id) {
      return new Response(JSON.stringify({ error: 'Order payment record not found' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Handle explicit failure reported by gateway modal
    if (status === 'failed') {
      await adminClient.from('payments').update({ status: 'failed', updated_at: new Date().toISOString() }).eq('id', paymentRow.id);
      await adminClient.from('orders').update({ payment_status: 'failed', updated_at: new Date().toISOString() }).eq('id', order_id);
      return new Response(JSON.stringify({ verified: false, status: 'failed' }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Prevent duplicate processing
    if (paymentRow.status === 'verified' && paymentRow.razorpay_payment_id === razorpay_payment_id) {
      return new Response(JSON.stringify({ verified: true, alreadyVerified: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    if (!razorpay_order_id || !razorpay_payment_id || !razorpay_signature || paymentRow.razorpay_order_id !== razorpay_order_id) {
      return new Response(JSON.stringify({ error: 'Invalid payment verification payload' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const expectedSig = await hmacSha256Hex(razorpayKeySecret, `${razorpay_order_id}|${razorpay_payment_id}`);
    if (!constantTimeEqual(expectedSig, razorpay_signature)) {
      await adminClient.from('payments').update({ status: 'failed', updated_at: new Date().toISOString() }).eq('id', paymentRow.id);
      return new Response(JSON.stringify({ error: 'Signature verification failed' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Server-to-server check with Razorpay Payments API
    const basicAuth = btoa(`${razorpayKeyId}:${razorpayKeySecret}`);
    const rzpPaymentRes = await fetch(`https://api.razorpay.com/v1/payments/${razorpay_payment_id}`, {
      headers: { Authorization: `Basic ${basicAuth}` },
    });
    const rzpPayment = await rzpPaymentRes.json();

    if (!rzpPaymentRes.ok || !['captured', 'authorized'].includes(rzpPayment.status)) {
      return new Response(JSON.stringify({ error: 'Payment not captured on Razorpay', gatewayStatus: rzpPayment.status }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const now = new Date().toISOString();
    await adminClient
      .from('payments')
      .update({
        razorpay_payment_id,
        razorpay_signature,
        status: 'verified',
        method_detail: rzpPayment.method || null,
        gateway_payload: rzpPayment,
        verified_at: now,
        updated_at: now,
      })
      .eq('id', paymentRow.id);

    await adminClient
      .from('orders')
      .update({
        payment_status: 'confirmed',
        order_status: 'Payment Confirmed',
        updated_at: now,
      })
      .eq('id', order_id);

    await adminClient.from('order_status_history').insert({
      order_id,
      status: 'Payment Confirmed',
      note: `Razorpay payment ${razorpay_payment_id} verified via server signature`,
      changed_by: authData.user.id,
    });

    return new Response(JSON.stringify({ verified: true, payment_id: razorpay_payment_id }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: err instanceof Error ? err.message : 'Verification error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
