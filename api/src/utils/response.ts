/**
 * Format respons sukses yang seragam.
 * { "success": true, "data": ..., "message": "..." }
 */
export function successResponse<T>(data: T, message = 'OK') {
  return { success: true, data, message };
}

/**
 * Format respons error yang seragam.
 * { "success": false, "error": { "code", "message", "details" } }
 */
export function errorResponse(
  code: string,
  message: string,
  details?: unknown,
) {
  return {
    success: false,
    error: { code, message, ...(details !== undefined ? { details } : {}) },
  };
}

