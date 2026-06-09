import axios from "axios";

export const API_BASE_URL =
  import.meta.env.VITE_API_BASE_URL || "http://localhost:5197/api";

export const apiClient = axios.create({
  baseURL: API_BASE_URL,
  timeout: 30000,
});

export type ApiResponse<T> = {
  success: boolean;
  data: T;
  message?: string;
};

export async function getApi<T>(url: string): Promise<T> {
  try {
    const res = await apiClient.get<ApiResponse<T>>(url);

    if (res.data && typeof res.data.success === "boolean") {
      if (!res.data.success) throw new Error(res.data.message || "API error");
      return res.data.data;
    }

    return res.data as any;
  } catch (err: any) {
    if (err?.message === "Network Error") {
      throw new Error(
        `Không kết nối được backend API tại ${API_BASE_URL}. ` +
        `Hãy chạy backend trước và kiểm tra VITE_API_BASE_URL trong file .env.`
      );
    }

    if (err?.code === "ECONNABORTED") {
      throw new Error(`Backend API timeout tại ${API_BASE_URL}.`);
    }

    if (err?.response?.data?.message) {
      throw new Error(err.response.data.message);
    }

    throw err;
  }
}
