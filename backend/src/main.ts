import { NestFactory } from '@nestjs/core';
import { NestExpressApplication } from '@nestjs/platform-express';
import { ValidationPipe } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import helmet from 'helmet';
import * as fs from 'fs';
import { join } from 'path';
import { AppModule } from './app.module';
import { HttpExceptionFilter } from './common/filters/http-exception.filter';
import { TransformInterceptor } from './common/interceptors/transform.interceptor';
import { UPLOADS_ROOT } from './modules/claims/claims.controller';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule);

  // Security HTTP headers (XSS, clickjacking, MIME sniffing, etc.)
  app.use(helmet());

  // Serve uploaded claim attachments (outside the /api prefix) at /uploads/*.
  fs.mkdirSync(UPLOADS_ROOT, { recursive: true });
  app.useStaticAssets(UPLOADS_ROOT, { prefix: '/uploads' });

  // CORS — restrict to configured origin in production.
  const allowedOrigin = process.env.CORS_ORIGIN ?? '*';
  app.enableCors({
    origin: allowedOrigin,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: allowedOrigin !== '*',
  });

  app.setGlobalPrefix('api');
  app.useGlobalPipes(
    new ValidationPipe({ whitelist: true, transform: true, forbidNonWhitelisted: true }),
  );
  app.useGlobalFilters(new HttpExceptionFilter());
  app.useGlobalInterceptors(new TransformInterceptor());
  // ThrottlerGuard is registered via APP_GUARD in AppModule (needs DI).

  const config = new DocumentBuilder()
    .setTitle('STB ReclamApp API')
    .setDescription(
      'API de gestion des réclamations clients — Société Tunisienne de Banque',
    )
    .setVersion('1.0')
    .addBearerAuth(
      { type: 'http', scheme: 'bearer', bearerFormat: 'JWT', in: 'header' },
      'access-token',
    )
    .addTag('auth', 'Authentification & gestion des sessions')
    .addTag('claims', 'Réclamations clients')
    .addTag('workflow', 'Suivi du workflow')
    .addTag('notifications', 'Notifications push / email')
    .addTag('chatbot', 'Assistant IA')
    .addTag('users', 'Profil utilisateur')
    .build();

  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup('api/docs', app, document, {
    swaggerOptions: { persistAuthorization: true },
  });

  const port = process.env.PORT ?? 3000;
  await app.listen(port);
  // eslint-disable-next-line no-console
  console.log(`STB ReclamApp API running on http://localhost:${port}/api`);
  // eslint-disable-next-line no-console
  console.log(`Swagger UI available at  http://localhost:${port}/api/docs`);
}
bootstrap();
