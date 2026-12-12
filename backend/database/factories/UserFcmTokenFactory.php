<?php

namespace Database\Factories;

use App\Models\UserFcmToken;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<UserFcmToken>
 */
class UserFcmTokenFactory extends Factory
{
    protected $model = UserFcmToken::class;

    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => \App\Models\User::factory(),
            'token' => 'fake-fcm-token-' . $this->faker->unique()->lexify('????????????????????????????????????????????????????????????????'),
            'device_name' => $this->faker->optional()->randomElement([
                'Samsung Galaxy S23',
                'iPhone 15',
                'Pixel 8',
                'Xiaomi 13',
                'Emulator',
            ]),
            'platform' => $this->faker->randomElement(['android', 'ios', 'web']),
            'is_active' => true,
            'last_used_at' => $this->faker->optional()->dateTimeBetween('-30 days', 'now'),
        ];
    }

    public function inactive(): static
    {
        return $this->state(fn (array $attributes) => [
            'is_active' => false,
        ]);
    }

    public function android(): static
    {
        return $this->state(fn (array $attributes) => [
            'platform' => 'android',
        ]);
    }

    public function ios(): static
    {
        return $this->state(fn (array $attributes) => [
            'platform' => 'ios',
        ]);
    }

    public function web(): static
    {
        return $this->state(fn (array $attributes) => [
            'platform' => 'web',
        ]);
    }
}
