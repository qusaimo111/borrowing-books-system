<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class OtpMail extends Mailable
{
    use Queueable, SerializesModels;

    public function __construct(
        public string $otp,
        public string $purpose = 'verify' // 'verify' أو 'reset'
    ) {}

    public function envelope(): Envelope
    {
        $subject = $this->purpose === 'reset'
            ? 'رمز إعادة تعيين كلمة المرور'
            : 'رمز التحقق لتفعيل حسابك';

        return new Envelope(subject: $subject);
    }

    public function content(): Content
    {
        $title = $this->purpose === 'reset'
            ? 'إعادة تعيين كلمة المرور'
            : 'تفعيل الحساب';

        return new Content(
            htmlString: "
                <div dir='rtl' style='font-family: Tahoma, Arial, sans-serif; padding: 20px; background: #f8fafc;'>
                    <div style='max-width: 480px; margin: auto; background: #fff; padding: 24px; border-radius: 12px; border: 1px solid #e2e8f0;'>
                        <h2 style='color: #00A8B5; margin-top: 0;'>{$title}</h2>
                        <p>رمز التحقق الخاص بك هو:</p>
                        <div style='font-size: 28px; font-weight: bold; letter-spacing: 6px; color: #0f172a; padding: 12px; background: #f1f5f9; text-align: center; border-radius: 8px;'>
                            {$this->otp}
                        </div>
                        <p style='color: #64748b; font-size: 13px; margin-top: 16px;'>صالح لمدة 10 دقائق فقط. إذا لم تطلب هذا الرمز يمكنك تجاهل الرسالة.</p>
                    </div>
                </div>
            "
        );
    }
}