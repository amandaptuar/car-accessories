import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.1';

async function hmacSha256Hex(secret: string, message: string): Promise<string> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey('raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(message));
  return Array.from(new Uint8Array(sig))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

Deno.serve(async (req) => {
  const webhookSecret = Deno.env.get('RAZORPAY_WEBHOOK_SECRET');
  if (!webhookSecret) {
    return new Response('Webhook secret not configured', { status: 503 });
  }

  const signature = req.headers.get('x-razorpay-signature');
  const rawBody = await req.text();
  if (!signature) {
    return new Response('Missing signature', { status: 400 });
  }

  const expected = await hmacSha256Hex(webhookSecret, rawBody);
  if (expected !== signature) {
    return new Response('Invalid signature', { status: 400 });
  }

  const event = JSON.parse(rawBody);
  const adminClient = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);

  const paymentEntity = event?.payload?.payment?.entity;
  if (paymentEntity?.order_id) {
    if (event.event === 'payment.captured') {
      const { data: pmt } = await adminClient
        .from('payments')
        .select('id, order_id, status')
        .eq('razorpay_order_id', paymentEntity.order_id)
        .single();

      if (pmt && pmt.status !== 'verified') {
        await adminClient.from('payments').update({
          razorpay_payment_id: paymentEntity.id,
          status: 'verified',
          method_detail: paymentEntity.method,
          verified_at: new Date().toISOString(),
        }).eq('id', pmt.id);

        await adminClient.from('orders').update({
          payment_status: 'confirmed',
          order_status: 'Payment Confirmed',
        }).eq('id', pmt.order_id);
      }
    } else if (event.event === 'payment.failed') {
      const { data: pmt } = await adminClient
        .from('payments')
        .select('id, order_id')
        .eq('razorpay_order_id', paymentEntity.order_id)
        .single();

      if (pmt) {
        await adminClient.from('payments').update({ status: 'failed' }).eq('id', pmt.id);
        await adminClient.from('orders').update({ payment_status: 'failed' }).eq('id', pmt.order_id);
      }
    }
  }

  return new Response(JSON.stringify({ received: true }), {
    status: 200,
    headers: { 'Content-Type': 'application/json' },
  });
});
