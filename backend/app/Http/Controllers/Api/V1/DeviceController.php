<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Device;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Str;

class DeviceController extends Controller
{
    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_uuid' => ['required', 'uuid'],
            'platform' => ['nullable', 'in:android,ios,web'],
            'app_version' => ['nullable', 'string', 'max:32'],
            'os_version' => ['nullable', 'string', 'max:32'],
            'model' => ['nullable', 'string', 'max:128'],
            'locale' => ['nullable', 'string', 'max:16'],
            'preferences' => ['nullable', 'array'],
        ]);

        $device = Device::firstOrNew(['device_uuid' => $data['device_uuid']]);
        $device->fill($data);
        $device->last_seen_at = now();
        $device->save();

        $token = $device->createToken('device:'.Str::limit($device->device_uuid, 8, ''))->plainTextToken;

        return response()->json([
            'device' => [
                'id' => $device->id,
                'device_uuid' => $device->device_uuid,
                'preferences' => $device->preferences,
                'daily_quota_bytes' => $device->dailyQuotaBytes(),
                'remaining_quota_bytes' => $device->remainingQuotaBytes(),
            ],
            'token' => $token,
        ]);
    }

    public function me(Request $request): JsonResponse
    {
        $device = $request->user();
        $device->touchSeen();

        return response()->json([
            'device' => [
                'id' => $device->id,
                'device_uuid' => $device->device_uuid,
                'preferences' => $device->preferences,
                'daily_quota_bytes' => $device->dailyQuotaBytes(),
                'remaining_quota_bytes' => $device->remainingQuotaBytes(),
            ],
        ]);
    }

    public function updatePreferences(Request $request): JsonResponse
    {
        $data = $request->validate([
            'preferences' => ['required', 'array'],
        ]);

        $device = $request->user();
        $device->preferences = $data['preferences'];
        $device->save();

        return response()->json(['ok' => true]);
    }
}
