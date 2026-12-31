<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class FcmService
{
    public static function sendToUser(?User $user, string $title, string $body, array $data = []): void
    {
        if (!$user) {
            return;
        }

        // 1. حفظ الإشعار في قاعدة البيانات ليظهر داخل شاشة الإشعارات (ويب وموبايل)
        try {
            $alreadyExists = DB::table('notifications')
                ->where('notifiable_id', $user->id)
                ->where('created_at', '>=', now()->subSeconds(5))
                ->where('data', 'like', '%' . $title . '%')
                ->exists();

            if (!$alreadyExists) {
                $payload = array_merge($data, [
                    'title' => $title,
                    'body' => $body,
                ]);

                DB::table('notifications')->insert([
                    'id' => (string) Str::uuid(),
                    'type' => 'App\\Notifications\\SystemNotification',
                    'notifiable_type' => $user->getMorphClass(),
                    'notifiable_id' => $user->id,
                    'data' => json_encode($payload, JSON_UNESCAPED_UNICODE),
                    'read_at' => null,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            }
        } catch (\Throwable $e) {
            Log::warning('DB notification save failed: ' . $e->getMessage());
        }

        // 2. إرسال إشعار Firebase الخارجي (فقط إذا كان للمستخدم fcm_token من الموبايل)
        if (empty($user->fcm_token)) {
            return;
        }

        $credentialsPath = base_path(env('FIREBASE_CREDENTIALS', 'storage/app/firebase-credentials.json'));
        if (!file_exists($credentialsPath)) {
            Log::warning('FCM skipped: credentials file not found.');
            return;
        }

        try {
            $creds = json_decode(file_get_contents($credentialsPath), true);
            $accessToken = self::getAccessToken($creds);

            if (!$accessToken) {
                return;
            }

            $message = [
                'token' => $user->fcm_token,
                'notification' => [
                    'title' => $title,
                    'body' => $body,
                ],
            ];

            if (!empty($data)) {
                $message['data'] = array_map(fn ($v) => (string) $v, $data);
            }

            $url = "https://fcm.googleapis.com/v1/projects/{$creds['project_id']}/messages:send";

            $response = Http::withToken($accessToken)->post($url, [
                'message' => $message,
            ]);

            if ($response->failed()) {
                Log::warning('FCM send failed: ' . $response->body());
            }
        } catch (\Throwable $e) {
            Log::warning('FCM exception: ' . $e->getMessage());
        }
    }

    private static function getAccessToken(array $creds): ?string
    {
        return Cache::remember('fcm_oauth_token', 3300, function () use ($creds) {
            $now = time();
            $header = self::base64UrlEncode(json_encode(['alg' => 'RS256', 'typ' => 'JWT']));
            $payload = self::base64UrlEncode(json_encode([
                'iss' => $creds['client_email'],
                'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
                'aud' => $creds['token_uri'] ?? 'https://oauth2.googleapis.com/token',
                'iat' => $now,
                'exp' => $now + 3600,
            ]));

            $signature = '';
            openssl_sign("{$header}.{$payload}", $signature, $creds['private_key'], OPENSSL_ALGO_SHA256);
            $jwt = "{$header}.{$payload}." . self::base64UrlEncode($signature);

            $response = Http::asForm()->post($creds['token_uri'] ?? 'https://oauth2.googleapis.com/token', [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => $jwt,
            ]);

            if ($response->failed()) {
                Log::warning('FCM OAuth token failed: ' . $response->body());
                return null;
            }

            return $response->json('access_token');
        });
    }

    private static function base64UrlEncode(string $data): string
    {
        return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
    }
}