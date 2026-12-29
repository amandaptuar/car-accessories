import React, { useEffect, useRef, useState } from 'react';

interface LazyImageProps extends React.ImgHTMLAttributes<HTMLImageElement> {
  src: string;
  alt: string;
  fallbackSrc?: string;
  eager?: boolean;
  wrapperClassName?: string;
}

export function LazyImage({
  src,
  alt,
  fallbackSrc = '/images/parts/oil-filter.jpg',
  eager = false,
  className = '',
  wrapperClassName = '',
  ...rest
}: LazyImageProps) {
  const imgRef = useRef<HTMLImageElement>(null);
  const [imgSrc, setImgSrc] = useState(src);
  const [loaded, setLoaded] = useState(false);

  useEffect(() => {
    setImgSrc(src);
    if (imgRef.current && imgRef.current.complete && imgRef.current.naturalWidth > 0 && imgRef.current.getAttribute('src') === src) {
      setLoaded(true);
      return;
    }
    setLoaded(false);

    // If an external https image stalls > 2.5s, fall back to local studio image so cards never hang
    if (src.startsWith('http') && fallbackSrc && src !== fallbackSrc) {
      const timer = setTimeout(() => {
        setImgSrc((cur) => (cur === src ? fallbackSrc : cur));
      }, 2500);
      return () => clearTimeout(timer);
    }
  }, [src, fallbackSrc]);

  useEffect(() => {
    if (imgRef.current && imgRef.current.complete && imgRef.current.naturalWidth > 0) {
      setLoaded(true);
    }
  }, []);

  return (
    <div className={`relative h-full w-full overflow-hidden ${wrapperClassName}`}>
      {!loaded && (
        <div
          aria-hidden="true"
          className="skeleton-shimmer absolute inset-0"
        />
      )}
      <img
        ref={imgRef}
        src={imgSrc}
        alt={alt}
        loading={eager ? 'eager' : 'lazy'}
        decoding="async"
        fetchPriority={eager ? 'high' : 'auto'}
        onLoad={() => setLoaded(true)}
        onError={() => {
          if (imgSrc !== fallbackSrc) {
            setImgSrc(fallbackSrc);
          } else {
            setLoaded(true);
          }
        }}
        className={`${className} transition-opacity duration-300 ${loaded ? 'opacity-100' : 'opacity-0'}`}
        {...rest}
      />
    </div>
  );
}
