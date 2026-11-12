import { z } from 'zod';

// ── PATCH /users/me ──────────────────────────────────────────────────
export const patchProfileSchema = z.object({
  name: z
    .string()
    .trim()
    .min(2, 'Nama minimal 2 karakter')
    .max(80, 'Nama maksimal 80 karakter')
    .optional(),
  notificationsEnabled: z.boolean().optional(),
  photoUrl: z.string().url('URL foto tidak valid').nullable().optional(),
});

// ── PUT /users/me/preferences (Onboarding) ───────────────────────────
export const preferencesSchema = z
  .object({
    spiceLevel: z
      .number()
      .int()
      .min(0, 'spiceLevel minimal 0')
      .max(3, 'spiceLevel maksimal 3'),
    halalOnly: z.boolean(),
    budgetMin: z
      .number()
      .int()
      .min(0, 'budgetMin tidak boleh negatif')
      .default(10_000),
    budgetMax: z
      .number()
      .int()
      .min(0, 'budgetMax tidak boleh negatif')
      .default(50_000),
    cuisines: z
      .array(z.string().trim().min(1))
      .min(1, 'Pilih minimal 1 masakan favorit')
      .max(10, 'Maksimal 10 masakan favorit'),
  })
  .refine((v) => v.budgetMin <= v.budgetMax, {
    message: 'budgetMin tidak boleh melebihi budgetMax',
    path: ['budgetMin'],
  });

export type PatchProfileInput   = z.infer<typeof patchProfileSchema>;
export type PreferencesInput    = z.infer<typeof preferencesSchema>;

