<?php

namespace App\Http\Requests\Student;

use Illuminate\Foundation\Http\FormRequest;

class StoreJournalRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'logbook_date' => ['required_without:journal_date', 'date'],
            'journal_date' => ['required_without:logbook_date', 'date'],
            'attendance_id' => ['nullable', 'exists:attendances,id'],
            'activity_id' => ['nullable', 'exists:activities,id'],
            'activity' => ['required', 'string'],
            'description' => ['nullable', 'string'],
            'start_time' => ['nullable', 'date_format:H:i'],
            'end_time' => ['nullable', 'date_format:H:i', 'after:start_time'],
            'result' => ['nullable', 'string'],
            'obstacles' => ['nullable', 'string'],
            'photo' => ['required', 'image', 'mimes:jpeg,jpg,png', 'max:5120'],
        ];
    }

    public function messages(): array
    {
        return [
            'photo.required' => 'Dokumentasi foto kegiatan wajib dilampirkan.',
            'photo.image' => 'Dokumentasi kegiatan harus berupa file gambar.',
            'photo.mimes' => 'Format dokumentasi foto harus JPG atau PNG.',
            'photo.max' => 'Ukuran dokumentasi foto maksimal 5 MB.',
        ];
    }

    public function getLogbookDate(): string
    {
        return (string) ($this->input('logbook_date') ?? $this->input('journal_date'));
    }
}
