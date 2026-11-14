<?php

namespace App\Http\Controllers;

use App\Models\Restaurant;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * Web (Nuxt) oturumu Sanctum SPA cookie'si ile açar. Mobil uygulama cookie kullanmaz:
 * isteğe `device_name` ekler ve yanıtta bir Bearer token alır.
 */
class AuthController extends Controller
{
    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'string', 'email', 'max:255', 'unique:users,email'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
            'restaurant_name' => ['required', 'string', 'max:120'],
            'device_name' => ['sometimes', 'string', 'max:255'],
        ]);

        $user = DB::transaction(function () use ($data) {
            $user = User::create([
                'name' => $data['name'],
                'email' => $data['email'],
                'password' => $data['password'],
            ]);

            $user->restaurant()->create([
                'name' => $data['restaurant_name'],
                'slug' => Restaurant::uniqueSlug($data['restaurant_name']),
            ]);

            return $user;
        });

        if (isset($data['device_name'])) {
            return response()->json($this->tokenPayload($user, $data['device_name']), 201);
        }

        Auth::login($user);
        $request->session()->regenerate();

        return response()->json($this->userPayload($user), 201);
    }

    public function login(Request $request): JsonResponse
    {
        $credentials = $request->validate([
            'email' => ['required', 'string', 'email'],
            'password' => ['required', 'string'],
        ]);
        $device = $request->validate(['device_name' => ['sometimes', 'string', 'max:255']])['device_name'] ?? null;

        if ($device !== null) {
            if (! Auth::guard('web')->validate($credentials)) {
                throw ValidationException::withMessages(['email' => 'E-posta veya şifre hatalı.']);
            }

            $user = User::where('email', $credentials['email'])->firstOrFail();

            return response()->json($this->tokenPayload($user, $device));
        }

        if (! Auth::attempt($credentials)) {
            throw ValidationException::withMessages(['email' => 'E-posta veya şifre hatalı.']);
        }

        $request->session()->regenerate();

        return response()->json($this->userPayload($request->user()));
    }

    public function logout(Request $request): Response
    {
        $token = $request->user()->currentAccessToken();

        if ($token instanceof PersonalAccessToken) {
            $token->delete();

            return response()->noContent();
        }

        Auth::guard('web')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return response()->noContent();
    }

    public function user(Request $request): JsonResponse
    {
        return response()->json($this->userPayload($request->user()));
    }

    private function tokenPayload(User $user, string $device): array
    {
        return $this->userPayload($user) + [
            'token' => $user->createToken($device)->plainTextToken,
        ];
    }

    private function userPayload(User $user): array
    {
        $restaurant = $user->restaurant;

        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'restaurant' => $restaurant?->toApi(),
        ];
    }
}
