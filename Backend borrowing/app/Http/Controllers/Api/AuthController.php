<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\OtpMail;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;

class AuthController extends Controller
{
    private function generateAndSendOtp(User $user, string $purpose = 'verify'): void
    {
        $otp = (string) random_int(100000, 999999);

        $user->update([
            'otp_code' => $otp,
            'otp_expires_at' => now()->addMinutes(10),
        ]);

        Mail::to($user->email)->send(new OtpMail($otp, $purpose));
    }

    // 1. تسجيل مستخدم جديد + إرسال OTP للإيميل
    public function register(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'phone' => 'required|string|max:20|unique:users,phone',
            'email' => 'required|email|max:255|unique:users,email',
            'password' => 'required|string|min:6|confirmed',
            'location' => 'nullable|string|max:255',
            'fcm_token' => 'nullable|string',
        ]);

        $user = User::create([
            'name' => $validated['name'],
            'phone' => $validated['phone'],
            'email' => $validated['email'],
            'password' => $validated['password'],
            'role' => 'user',
            'location' => $validated['location'] ?? null,
            'fcm_token' => $validated['fcm_token'] ?? null,
        ]);

        $this->generateAndSendOtp($user, 'verify');

        return response()->json([
            'status' => true,
            'requires_verification' => true,
            'message' => 'تم إنشاء الحساب، يرجى إدخال رمز التحقق المرسل إلى بريدك الإلكتروني',
            'email' => $user->email,
        ], 201);
    }

    // 2. التحقق من رمز الـ OTP لتفعيل الحساب
    public function verifyOtp(Request $request)
    {
        $validated = $request->validate([
            'email' => 'required|email',
            'otp' => 'required|string|size:6',
            'fcm_token' => 'nullable|string',
        ]);

        $user = User::where('email', $validated['email'])->first();

        if (!$user || $user->otp_code !== $validated['otp']) {
            return response()->json([
                'status' => false,
                'message' => 'رمز التحقق غير صحيح',
            ], 422);
        }

        if (!$user->otp_expires_at || now()->greaterThan($user->otp_expires_at)) {
            return response()->json([
                'status' => false,
                'message' => 'انتهت صلاحية رمز التحقق، يرجى طلب رمز جديد',
            ], 422);
        }

        $user->update([
            'email_verified_at' => now(),
            'otp_code' => null,
            'otp_expires_at' => null,
            'fcm_token' => $validated['fcm_token'] ?? $user->fcm_token,
        ]);

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'status' => true,
            'message' => 'تم تفعيل الحساب بنجاح',
            'user' => $user->fresh(),
            'token' => $token,
        ]);
    }

    // 3. إعادة إرسال رمز التحقق
    public function resendOtp(Request $request)
    {
        $validated = $request->validate([
            'email' => 'required|email|exists:users,email',
        ]);

        $user = User::where('email', $validated['email'])->first();

        if ($user->email_verified_at) {
            return response()->json([
                'status' => false,
                'message' => 'الحساب مفعّل بالفعل',
            ], 422);
        }

        $this->generateAndSendOtp($user, 'verify');

        return response()->json([
            'status' => true,
            'message' => 'تم إرسال رمز تحقق جديد إلى بريدك الإلكتروني',
        ]);
    }

    // 4. تسجيل الدخول
    public function login(Request $request)
    {
        $validated = $request->validate([
            'phone' => 'required|string',
            'password' => 'required|string',
            'fcm_token' => 'nullable|string',
        ]);

        $user = User::where('phone', $validated['phone'])->first();

        if (!$user || !Hash::check($validated['password'], $user->password)) {
            return response()->json([
                'status' => false,
                'message' => 'رقم الموبايل أو كلمة المرور غير صحيحة',
            ], 401);
        }

        // منع الدخول فقط إذا كان المستخدم سجل بإيميل ولم يفعّله بعد
        if ($user->role === 'user' && !empty($user->email) && is_null($user->email_verified_at)) {
            $this->generateAndSendOtp($user, 'verify');

            return response()->json([
                'status' => false,
                'requires_verification' => true,
                'email' => $user->email,
                'message' => 'الحساب غير مفعّل، تم إرسال رمز تحقق جديد إلى بريدك الإلكتروني',
            ], 403);
        }

        if (!empty($validated['fcm_token'])) {
            $user->update(['fcm_token' => $validated['fcm_token']]);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'status' => true,
            'message' => 'تم تسجيل الدخول بنجاح',
            'user' => $user,
            'token' => $token,
        ]);
    }

    // 5. نسيان كلمة المرور (إرسال OTP للإيميل)
    public function forgotPassword(Request $request)
    {
        $validated = $request->validate([
            'email' => 'required|email|exists:users,email',
        ]);

        $user = User::where('email', $validated['email'])->first();
        $this->generateAndSendOtp($user, 'reset');

        return response()->json([
            'status' => true,
            'message' => 'تم إرسال رمز إعادة تعيين كلمة المرور إلى بريدك الإلكتروني',
        ]);
    }

    // 6. إعادة تعيين كلمة المرور باستخدام الـ OTP
    public function resetPassword(Request $request)
    {
        $validated = $request->validate([
            'email' => 'required|email|exists:users,email',
            'otp' => 'required|string|size:6',
            'password' => 'required|string|min:6|confirmed',
        ]);

        $user = User::where('email', $validated['email'])->first();

        if (!$user || $user->otp_code !== $validated['otp']) {
            return response()->json([
                'status' => false,
                'message' => 'رمز التحقق غير صحيح',
            ], 422);
        }

        if (!$user->otp_expires_at || now()->greaterThan($user->otp_expires_at)) {
            return response()->json([
                'status' => false,
                'message' => 'انتهت صلاحية رمز التحقق',
            ], 422);
        }

        $user->update([
            'password' => $validated['password'],
            'otp_code' => null,
            'otp_expires_at' => null,
            'email_verified_at' => $user->email_verified_at ?? now(),
        ]);

        // تسجيل خروج من الجلسات القديمة أماناً
        $user->tokens()->delete();

        return response()->json([
            'status' => true,
            'message' => 'تم تغيير كلمة المرور بنجاح، يمكنك تسجيل الدخول الآن',
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'status' => true,
            'message' => 'تم تسجيل الخروج بنجاح',
        ]);
    }

    public function profile(Request $request)
    {
        return response()->json([
            'status' => true,
            'user' => $request->user(),
        ]);
    }
}