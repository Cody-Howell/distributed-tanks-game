/**
 * API utilities for making requests through Nginx
 * All requests go through the /api/ endpoint which Nginx routes to the backend
 */

interface FetchOptions extends RequestInit {
  timeout?: number;
}

const DEFAULT_TIMEOUT = 10000; // 10 seconds

/**
 * Make an API request through Nginx proxy
 * @param endpoint - The API endpoint (e.g., "/api/health", "/api/users")
 * @param options - Fetch options including optional timeout
 */
export async function apiCall<T = any>(
  endpoint: string,
  options: FetchOptions = {}
): Promise<T> {
  const { timeout = DEFAULT_TIMEOUT, ...fetchOptions } = options;

  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), timeout);

  try {
    // Ensure endpoint starts with /api/
    const fullEndpoint = endpoint.startsWith('/api/') ? endpoint : `/api/${endpoint}`;

    const response = await fetch(fullEndpoint, {
      ...fetchOptions,
      signal: controller.signal,
    });

    if (!response.ok) {
      throw new Error(`API Error: ${response.status} ${response.statusText}`);
    }

    return await response.json();
  } catch (error) {
    if (error instanceof Error && error.name === 'AbortError') {
      throw new Error(`API request timeout (${timeout}ms)`);
    }
    throw error;
  } finally {
    clearTimeout(timeoutId);
  }
}

/**
 * GET request through Nginx
 */
export function apiGet<T = any>(endpoint: string, options?: FetchOptions) {
  return apiCall<T>(endpoint, { ...options, method: 'GET' });
}

/**
 * POST request through Nginx
 */
export function apiPost<T = any>(
  endpoint: string,
  body?: any,
  options?: FetchOptions
) {
  return apiCall<T>(endpoint, {
    ...options,
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      ...options?.headers,
    },
    body: body ? JSON.stringify(body) : undefined,
  });
}

/**
 * PUT request through Nginx
 */
export function apiPut<T = any>(
  endpoint: string,
  body?: any,
  options?: FetchOptions
) {
  return apiCall<T>(endpoint, {
    ...options,
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      ...options?.headers,
    },
    body: body ? JSON.stringify(body) : undefined,
  });
}

/**
 * DELETE request through Nginx
 */
export function apiDelete<T = any>(endpoint: string, options?: FetchOptions) {
  return apiCall<T>(endpoint, { ...options, method: 'DELETE' });
}
