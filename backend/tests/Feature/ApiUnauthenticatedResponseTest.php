<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Klien non-Flutter (curl, ESP32) tidak selalu mengirim Accept: application/json.
 * Request tanpa token harus tetap dijawab 401 JSON, bukan 500/redirect.
 */
class ApiUnauthenticatedResponseTest extends TestCase
{
    use RefreshDatabase;

    public function test_plain_request_to_protected_route_returns_401_json(): void
    {
        $this->get('/api/devices')
            ->assertUnauthorized()
            ->assertJsonStructure(['message']);
    }

    public function test_every_protected_route_group_behaves_the_same(): void
    {
        foreach (['/api/plants', '/api/harvests', '/api/ai-analysis'] as $uri) {
            $this->get($uri)->assertUnauthorized();
        }
    }
}
