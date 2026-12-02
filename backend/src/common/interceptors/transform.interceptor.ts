import {
  CallHandler,
  ExecutionContext,
  Injectable,
  NestInterceptor,
} from '@nestjs/common';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';

export interface ApiResponse<T> {
  success: boolean;
  data: T;
  message?: string;
  meta?: unknown;
}

/**
 * Wraps every successful response in { success, data, message?, meta? }.
 * If a handler returns { data, message, meta }, those fields are lifted out.
 */
@Injectable()
export class TransformInterceptor<T> implements NestInterceptor<T, ApiResponse<T>> {
  intercept(_context: ExecutionContext, next: CallHandler): Observable<ApiResponse<T>> {
    return next.handle().pipe(
      map((payload: any) => {
        if (payload && typeof payload === 'object' && 'data' in payload) {
          return {
            success: true,
            data: payload.data,
            message: payload.message,
            meta: payload.meta,
          };
        }
        return { success: true, data: payload };
      }),
    );
  }
}
