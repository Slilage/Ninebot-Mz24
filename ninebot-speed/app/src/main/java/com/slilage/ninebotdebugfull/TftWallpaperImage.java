package com.slilage.ninebotdebugfull;

import android.content.ContentResolver;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.ImageDecoder;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import android.media.ExifInterface;
import android.net.Uri;
import android.os.Build;
import java.io.IOException;
import java.io.InputStream;

final class TftWallpaperImage {
    private TftWallpaperImage() {
    }

    static byte[] read(ContentResolver resolver, Uri uri) throws IOException {
        Bitmap source = decode(resolver, uri);
        if (source == null) {
            throw new IOException("无法读取这张图片。");
        }
        try {
            return read(source, source.getWidth() * 0.5f, source.getHeight() * 0.5f, 1.0f);
        } finally {
            source.recycle();
        }
    }

    static byte[] read(ContentResolver resolver, Uri uri, float centerX, float centerY, float zoom) throws IOException {
        Bitmap source = decode(resolver, uri);
        if (source == null) {
            throw new IOException("无法读取这张图片。");
        }
        try {
            return read(source, centerX, centerY, zoom);
        } finally {
            source.recycle();
        }
    }

    static byte[] read(Bitmap source, float centerX, float centerY, float zoom) {
        Bitmap scaled = Bitmap.createBitmap(120, 145, Bitmap.Config.ARGB_8888);
        try {
            Canvas canvas = new Canvas(scaled);
            canvas.drawColor(-16777216);
            float scale = Math.max(120 / source.getWidth(), 145 / source.getHeight()) * Math.max(1.0f, zoom);
            float left = (120 * 0.5f) - (centerX * scale);
            float top = (145 * 0.5f) - (centerY * scale);
            canvas.drawBitmap(source, (Rect) null, new RectF(left, top, (source.getWidth() * scale) + left, (source.getHeight() * scale) + top), new Paint(2));
            int[] pixels = new int[120 * 145];
            scaled.getPixels(pixels, 0, 120, 0, 0, 120, 145);
            return TftWallpaperProtocol.pack(pixels);
        } finally {
            scaled.recycle();
        }
    }

    static Bitmap preview(ContentResolver resolver, Uri uri) throws IOException {
        Bitmap bitmap = decode(resolver, uri);
        if (bitmap == null) {
            throw new IOException("无法读取这张图片。");
        }
        return bitmap;
    }

    private static Bitmap decode(ContentResolver resolver, Uri uri) throws IOException {
        if (Build.VERSION.SDK_INT >= 28) {
            return ImageDecoder.decodeBitmap(ImageDecoder.createSource(resolver, uri), new ImageDecoder.OnHeaderDecodedListener() {
                @Override // android.graphics.ImageDecoder.OnHeaderDecodedListener
                public final void onHeaderDecoded(ImageDecoder imageDecoder, ImageDecoder.ImageInfo imageInfo, ImageDecoder.Source source) {
                    TftWallpaperImage.lambda$decode$0(imageDecoder, imageInfo, source);
                }
            });
        }
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inJustDecodeBounds = true;
        InputStream stream = resolver.openInputStream(uri);
        try {
            BitmapFactory.decodeStream(stream, null, options);
            if (stream != null) {
                stream.close();
            }
            if (options.outWidth <= 0 || options.outHeight <= 0) {
                return null;
            }
            options.inSampleSize = sampleSize(options.outWidth, options.outHeight);
            options.inJustDecodeBounds = false;
            stream = resolver.openInputStream(uri);
            try {
                Bitmap bitmap = BitmapFactory.decodeStream(stream, null, options);
                if (stream != null) {
                    stream.close();
                }
                if (bitmap == null) {
                    return null;
                }
                int orientation = 1;
                try {
                    InputStream stream2 = resolver.openInputStream(uri);
                    if (stream2 != null) {
                        try {
                            orientation = new ExifInterface(stream2).getAttributeInt("Orientation", 1);
                        } finally {
                        }
                    }
                    if (stream2 != null) {
                        stream2.close();
                    }
                } catch (IOException e) {
                }
                Matrix transform = new Matrix();
                switch (orientation) {
                    case 2:
                        transform.setScale(-1.0f, 1.0f);
                        break;
                    case 3:
                        transform.setRotate(180.0f);
                        break;
                    case 4:
                        transform.setScale(1.0f, -1.0f);
                        break;
                    case 5:
                        transform.setRotate(90.0f);
                        transform.postScale(-1.0f, 1.0f);
                        break;
                    case 6:
                        transform.setRotate(90.0f);
                        break;
                    case 7:
                        transform.setRotate(-90.0f);
                        transform.postScale(-1.0f, 1.0f);
                        break;
                    case 8:
                        transform.setRotate(-90.0f);
                        break;
                    default:
                        return bitmap;
                }
                Bitmap corrected = Bitmap.createBitmap(bitmap, 0, 0, bitmap.getWidth(), bitmap.getHeight(), transform, false);
                if (corrected != bitmap) {
                    bitmap.recycle();
                }
                return corrected;
            } finally {
            }
        } finally {
        }
    }

    static /* synthetic */ void lambda$decode$0(ImageDecoder decoder, ImageDecoder.ImageInfo info, ImageDecoder.Source source) {
        decoder.setAllocator(1);
        decoder.setTargetSampleSize(sampleSize(info.getSize().getWidth(), info.getSize().getHeight()));
    }

    private static int sampleSize(int width, int height) {
        int sample = 1;
        while (Math.max(width, height) / sample > 2048
                || (width / (sample * 2) >= 240 && height / (sample * 2) >= 290)) {
            sample *= 2;
        }
        return sample;
    }
}
