<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Information;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class InformationController extends Controller
{
    // ==========================================
    // INFORMASI PUBLIK
    // ==========================================

    public function index(): JsonResponse
    {
        $information = Information::with('category')
            ->where('status', 'published')
            ->whereNotNull('published_at')
            ->where('published_at', '<=', now())
            ->latest('published_at')
            ->paginate(10);

        return response()->json([
            'success' => true,
            'message' => 'Data informasi berhasil diambil.',
            'data' => $information,
        ]);
    }

    public function show(string $slug): JsonResponse
    {
        $information = Information::with('category')
            ->where('status', 'published')
            ->whereNotNull('published_at')
            ->where('published_at', '<=', now())
            ->where('slug', $slug)
            ->firstOrFail();

        return response()->json([
            'success' => true,
            'message' => 'Detail informasi berhasil diambil.',
            'data' => $information,
        ]);
    }

    public function categories(): JsonResponse
    {
        $categories = Category::whereHas('information', function ($query) {
            $query->where('status', 'published')
                ->whereNotNull('published_at')
                ->where('published_at', '<=', now());
        })->orderBy('name')->get();

        return response()->json([
            'success' => true,
            'message' => 'Kategori informasi berhasil diambil.',
            'data' => $categories,
        ]);
    }

    // ==========================================
    // INFORMASI ADMIN
    // ==========================================

    public function adminIndex(Request $request): JsonResponse
    {
        $query = Information::with('category')->latest();

        if ($request->filled('search')) {
            $search = $request->search;

            $query->where(function ($q) use ($search) {
                $q->where('title', 'like', "%{$search}%")
                    ->orWhere('content', 'like', "%{$search}%");
            });
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data informasi admin berhasil diambil.',
            'data' => $query->paginate(10),
        ]);
    }

    public function adminStore(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'category_id' => ['required', 'exists:categories,id'],
            'title' => ['required', 'string', 'max:255'],
            'excerpt' => ['nullable', 'string'],
            'content' => ['required', 'string'],
            'image' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
            'status' => ['required', Rule::in(['draft', 'published'])],
            'published_at' => ['nullable', 'date'],
        ]);

        $validated['slug'] = $this->generateSlug($validated['title']);

        if ($request->hasFile('image')) {
            $validated['image'] = $request->file('image')
                ->store('informasi', 'public');
        }

        if ($validated['status'] === 'published' && empty($validated['published_at'])) {
            $validated['published_at'] = now();
        }

        $information = Information::create($validated);

        return response()->json([
            'success' => true,
            'message' => 'Informasi berhasil ditambahkan.',
            'data' => $information->load('category'),
        ], 201);
    }

    public function adminUpdate(Request $request, int $id): JsonResponse
    {
        $information = Information::findOrFail($id);

        $validated = $request->validate([
            'category_id' => ['sometimes', 'required', 'exists:categories,id'],
            'title' => ['sometimes', 'required', 'string', 'max:255'],
            'excerpt' => ['nullable', 'string'],
            'content' => ['sometimes', 'required', 'string'],
            'image' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
            'status' => ['sometimes', 'required', Rule::in(['draft', 'published'])],
            'published_at' => ['nullable', 'date'],
        ]);

        if (isset($validated['title'])) {
            $validated['slug'] = $this->generateSlug(
                $validated['title'],
                $information->id
            );
        }

        if ($request->hasFile('image')) {
            if ($information->image) {
                Storage::disk('public')->delete($information->image);
            }

            $validated['image'] = $request->file('image')
                ->store('informasi', 'public');
        }

        $newStatus = $validated['status'] ?? $information->status;

        if ($newStatus === 'published') {
            if (array_key_exists('published_at', $validated)) {
                $validated['published_at'] ??= now();
            } elseif (!$information->published_at) {
                $validated['published_at'] = now();
            }
        }

        $information->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Informasi berhasil diperbarui.',
            'data' => $information->fresh()->load('category'),
        ]);
    }

    public function adminDestroy(int $id): JsonResponse
    {
        $information = Information::findOrFail($id);

        if ($information->image) {
            Storage::disk('public')->delete($information->image);
        }

        $information->delete();

        return response()->json([
            'success' => true,
            'message' => 'Informasi berhasil dihapus.',
        ]);
    }

    // ==========================================
    // GENERATE SLUG OTOMATIS
    // ==========================================

    private function generateSlug(string $title, ?int $ignoreId = null): string
    {
        $slug = Str::slug($title);
        $originalSlug = $slug;
        $counter = 1;

        while (
            Information::where('slug', $slug)
                ->when($ignoreId, function ($query) use ($ignoreId) {
                    $query->where('id', '!=', $ignoreId);
                })
                ->exists()
        ) {
            $slug = $originalSlug . '-' . $counter;
            $counter++;
        }

        return $slug;
    }
}
