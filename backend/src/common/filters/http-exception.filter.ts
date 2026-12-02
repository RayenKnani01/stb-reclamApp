import {
  ExceptionFilter,
  Catch,
  ArgumentsHost,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import { Response } from 'express';

@Catch()
export class HttpExceptionFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();

    const status =
      exception instanceof HttpException
        ? exception.getStatus()
        : HttpStatus.INTERNAL_SERVER_ERROR;

    let error = 'INTERNAL_ERROR';
    let message = 'Une erreur interne est survenue';

    if (exception instanceof HttpException) {
      const res = exception.getResponse() as any;
      message = Array.isArray(res?.message) ? res.message.join(', ') : res?.message ?? message;
      error = res?.error ?? exception.name;
    }

    response.status(status).json({ success: false, error, message });
  }
}
