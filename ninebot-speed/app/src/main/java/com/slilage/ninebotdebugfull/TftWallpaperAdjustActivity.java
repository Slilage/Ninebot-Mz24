package com.slilage.ninebotdebugfull;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import android.net.Uri;
import android.os.Bundle;
import android.provider.MediaStore;
import android.view.MotionEvent;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.IOException;

public final class TftWallpaperAdjustActivity extends Activity {
    static final String EXTRA_CENTER_X = "wallpaper_center_x";
    static final String EXTRA_CENTER_Y = "wallpaper_center_y";
    static final String EXTRA_ZOOM = "wallpaper_zoom";
    private WallpaperAdjustView preview;
    private TextView status;

    static boolean openAlbum(Activity owner, int requestCode) {
        Intent album = new Intent("android.intent.action.PICK", MediaStore.Images.Media.EXTERNAL_CONTENT_URI).setType("image/*");
        try {
            owner.startActivityForResult(album, requestCode);
            return true;
        } catch (ActivityNotFoundException e) {
            Intent document = new Intent("android.intent.action.OPEN_DOCUMENT").addCategory("android.intent.category.OPENABLE").setType("image/*");
            try {
                owner.startActivityForResult(document, requestCode);
                return true;
            } catch (ActivityNotFoundException e2) {
                return false;
            }
        }
    }

    @Override // android.app.Activity
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(AppUi.BG);
        getWindow().setNavigationBarColor(AppUi.BG);
        final Uri uri = getIntent().getData();
        if (uri == null) {
            finish();
            return;
        }
        LinearLayout column = AppUi.column(this);
        column.setBackgroundColor(AppUi.BG);
        column.setPadding(AppUi.dp(this, 16.0f), AppUi.dp(this, 14.0f), AppUi.dp(this, 16.0f), AppUi.dp(this, 16.0f));
        TextView title = AppUi.text(this, "调整首页背景", 20.0f, AppUi.TEXT);
        AppUi.bold(title);
        column.addView(title, new LinearLayout.LayoutParams(-1, AppUi.dp(this, 34.0f)));
        this.status = AppUi.text(this, "正在读取图片…", 13.0f, AppUi.MUTED);
        column.addView(this.status, new LinearLayout.LayoutParams(-1, AppUi.dp(this, 30.0f)));
        this.preview = new WallpaperAdjustView();
        column.addView(this.preview, new LinearLayout.LayoutParams(-1, 0, 1.0f));
        TextView help = AppUi.text(this, "单指拖动 · 双指缩放 · 预览区域就是仪表显示区域", 12.0f, AppUi.MUTED);
        help.setGravity(17);
        column.addView(help, new LinearLayout.LayoutParams(-1, AppUi.dp(this, 34.0f)));
        LinearLayout actions = new LinearLayout(this);
        actions.setOrientation(0);
        TextView cancel = AppUi.button(this, "取消", false);
        TextView reset = AppUi.button(this, "重置", false);
        final TextView use = AppUi.button(this, "使用此区域", true);
        actions.addView(cancel, new LinearLayout.LayoutParams(0, AppUi.dp(this, 52.0f), 1.0f));
        actions.addView(reset, new LinearLayout.LayoutParams(0, AppUi.dp(this, 52.0f), 1.0f));
        actions.addView(use, new LinearLayout.LayoutParams(0, AppUi.dp(this, 52.0f), 1.35f));
        column.addView(actions);
        cancel.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftWallpaperAdjustActivity.this.lambda$onCreate$0(view);
            }
        });
        reset.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftWallpaperAdjustActivity.this.lambda$onCreate$1(view);
            }
        });
        use.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftWallpaperAdjustActivity.this.lambda$onCreate$2(uri, view);
            }
        });
        setContentView(column);
        new Thread(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftWallpaperAdjustActivity.this.lambda$onCreate$5(uri, use);
            }
        }, "tft-wallpaper-preview").start();
    }

    public /* synthetic */ void lambda$onCreate$0(View v) {
        finish();
    }

    public /* synthetic */ void lambda$onCreate$1(View v) {
        this.preview.resetView();
    }

    public /* synthetic */ void lambda$onCreate$2(Uri uri, View v) {
        apply(uri);
    }

    public /* synthetic */ void lambda$onCreate$5(Uri uri, final TextView use) {
        try {
            final Bitmap bitmap = TftWallpaperImage.preview(getContentResolver(), uri);
            runOnUiThread(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftWallpaperAdjustActivity.this.lambda$onCreate$3(bitmap);
                }
            });
        } catch (IOException error) {
            runOnUiThread(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftWallpaperAdjustActivity.this.lambda$onCreate$4(error, use);
                }
            });
        }
    }

    public /* synthetic */ void lambda$onCreate$3(Bitmap bitmap) {
        if (isFinishing() || isDestroyed()) {
            bitmap.recycle();
        } else {
            this.preview.setBitmap(bitmap);
            this.status.setText(bitmap.getWidth() + " × " + bitmap.getHeight());
        }
    }

    public /* synthetic */ void lambda$onCreate$4(IOException error, TextView use) {
        this.status.setText(error.getMessage());
        use.setEnabled(false);
    }

    private void apply(Uri uri) {
        if (this.preview.ready()) {
            getIntent().setData(uri);
            getIntent().putExtra(EXTRA_CENTER_X, this.preview.centerX());
            getIntent().putExtra(EXTRA_CENTER_Y, this.preview.centerY());
            getIntent().putExtra(EXTRA_ZOOM, this.preview.zoom());
            setResult(-1, getIntent());
            finish();
        }
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        if (this.preview != null) {
            this.preview.release();
        }
        super.onDestroy();
    }

    private final class WallpaperAdjustView extends View {
        private Bitmap bitmap;
        private float centerX;
        private float centerY;
        private float lastX;
        private float lastY;
        private final Paint paint;
        private float pinchDistance;
        private float pinchMidX;
        private float pinchMidY;
        private float zoom;

        WallpaperAdjustView() {
            super(TftWallpaperAdjustActivity.this);
            this.paint = new Paint(2);
            this.zoom = 1.0f;
            setBackgroundColor(AppUi.BG);
        }

        void setBitmap(Bitmap value) {
            this.bitmap = value;
            resetView();
        }

        void resetView() {
            if (this.bitmap != null) {
                this.centerX = this.bitmap.getWidth() * 0.5f;
                this.centerY = this.bitmap.getHeight() * 0.5f;
                this.zoom = 1.0f;
                invalidate();
            }
        }

        boolean ready() {
            return (this.bitmap == null || this.bitmap.isRecycled()) ? false : true;
        }

        float centerX() {
            return this.centerX;
        }

        float centerY() {
            return this.centerY;
        }

        float zoom() {
            return this.zoom;
        }

        @Override // android.view.View
        protected void onDraw(Canvas canvas) {
            super.onDraw(canvas);
            if (!ready() || getWidth() == 0 || getHeight() == 0) {
                return;
            }
            RectF frame = previewFrame();
            float scale = Math.max(frame.width() / this.bitmap.getWidth(), frame.height() / this.bitmap.getHeight()) * this.zoom;
            float left = frame.centerX() - (this.centerX * scale);
            float top = frame.centerY() - (this.centerY * scale);
            canvas.drawBitmap(this.bitmap, (Rect) null, new RectF(left, top, (this.bitmap.getWidth() * scale) + left, (this.bitmap.getHeight() * scale) + top), this.paint);
            this.paint.setStyle(Paint.Style.STROKE);
            this.paint.setStrokeWidth(AppUi.dp(TftWallpaperAdjustActivity.this, 1.0f));
            this.paint.setColor(AppUi.ACCENT);
            canvas.drawRect(frame, this.paint);
            this.paint.setStyle(Paint.Style.FILL);
        }

        @Override // android.view.View
        public boolean onTouchEvent(MotionEvent event) {
            if (!ready()) {
                return true;
            }
            if (event.getActionMasked() == 0) {
                this.lastX = event.getX();
                this.lastY = event.getY();
                return true;
            }
            if (event.getActionMasked() == 5 && event.getPointerCount() >= 2) {
                this.pinchDistance = distance(event);
                this.pinchMidX = midpointX(event);
                this.pinchMidY = midpointY(event);
                return true;
            }
            if (event.getActionMasked() == 2) {
                float scale = displayScale();
                if (event.getPointerCount() >= 2 && this.pinchDistance > 0.0f) {
                    float current = distance(event);
                    float factor = current / this.pinchDistance;
                    RectF frame = previewFrame();
                    setZoom(this.zoom * factor, this.pinchMidX - frame.centerX(), this.pinchMidY - frame.centerY(), scale, midpointX(event) - this.pinchMidX, midpointY(event) - this.pinchMidY);
                    this.pinchDistance = current;
                    this.pinchMidX = midpointX(event);
                    this.pinchMidY = midpointY(event);
                } else {
                    float dx = event.getX() - this.lastX;
                    float dy = event.getY() - this.lastY;
                    RectF frame2 = previewFrame();
                    if (frame2.contains(event.getX(), event.getY()) || frame2.contains(this.lastX, this.lastY)) {
                        this.centerX -= dx / scale;
                        this.centerY -= dy / scale;
                    }
                    clampCenter();
                    this.lastX = event.getX();
                    this.lastY = event.getY();
                    invalidate();
                }
                return true;
            }
            if (event.getActionMasked() == 6) {
                this.pinchDistance = 0.0f;
                int remaining = event.getActionIndex() == 0 ? 1 : 0;
                if (event.getPointerCount() > remaining) {
                    this.lastX = event.getX(remaining);
                    this.lastY = event.getY(remaining);
                }
                return true;
            }
            if (event.getActionMasked() != 1 && event.getActionMasked() != 3) {
                return true;
            }
            this.pinchDistance = 0.0f;
            return true;
        }

        private float displayScale() {
            RectF frame = previewFrame();
            return Math.max(frame.width() / this.bitmap.getWidth(), frame.height() / this.bitmap.getHeight()) * this.zoom;
        }

        private void setZoom(float value, float focusX, float focusY, float oldScale, float panX, float panY) {
            float next = Math.max(1.0f, Math.min(6.0f, value));
            float sourceX = this.centerX + (focusX / oldScale);
            float sourceY = this.centerY + (focusY / oldScale);
            this.zoom = next;
            float nextScale = displayScale();
            this.centerX = sourceX - ((focusX + panX) / nextScale);
            this.centerY = sourceY - ((focusY + panY) / nextScale);
            clampCenter();
            invalidate();
        }

        private void clampCenter() {
            RectF frame = previewFrame();
            float targetScale = Math.max(frame.width() / this.bitmap.getWidth(), frame.height() / this.bitmap.getHeight()) * this.zoom;
            float halfW = frame.width() / (targetScale * 2.0f);
            float halfH = frame.height() / (2.0f * targetScale);
            this.centerX = Math.max(halfW, Math.min(this.bitmap.getWidth() - halfW, this.centerX));
            this.centerY = Math.max(halfH, Math.min(this.bitmap.getHeight() - halfH, this.centerY));
        }

        private float distance(MotionEvent event) {
            float dx = event.getX(1) - event.getX(0);
            float dy = event.getY(1) - event.getY(0);
            return (float) Math.hypot(dx, dy);
        }

        private float midpointX(MotionEvent event) {
            return (event.getX(0) + event.getX(1)) * 0.5f;
        }

        private float midpointY(MotionEvent event) {
            return (event.getY(0) + event.getY(1)) * 0.5f;
        }

        private RectF previewFrame() {
            float frameWidth = Math.min(getWidth(), getHeight() * 0.82758623f);
            float frameHeight = frameWidth / 0.82758623f;
            float left = (getWidth() - frameWidth) * 0.5f;
            float top = (getHeight() - frameHeight) * 0.5f;
            return new RectF(left, top, left + frameWidth, top + frameHeight);
        }

        void release() {
            if (this.bitmap != null && !this.bitmap.isRecycled()) {
                this.bitmap.recycle();
            }
            this.bitmap = null;
        }
    }
}
