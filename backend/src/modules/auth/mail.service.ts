import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as nodemailer from 'nodemailer';
import type { Transporter } from 'nodemailer';

@Injectable()
export class MailService implements OnModuleInit {
  private readonly logger = new Logger(MailService.name);
  private transporter: Transporter;

  async onModuleInit() {
    this.transporter = nodemailer.createTransport({
      host: process.env.SMTP_HOST ?? 'smtp.gmail.com',
      port: Number(process.env.SMTP_PORT ?? 587),
      secure: false, // STARTTLS on port 587
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASS,
      },
    });

    // Verify SMTP connection at startup so misconfiguration is caught early.
    try {
      await this.transporter.verify();
      this.logger.log('SMTP connection verified ✓');
    } catch (err) {
      this.logger.error(
        'SMTP connection FAILED — OTP emails will not be sent. ' +
        'Check SMTP_USER / SMTP_PASS in your .env file.',
        (err as Error).message,
      );
    }
  }

  async sendOtp(email: string, otp: string, fullName: string): Promise<void> {
    await this._sendOtpEmail({
      email,
      otp,
      subject: 'Votre code de vérification STB',
      heading: 'Vérification de votre compte',
      intro: `Bonjour <strong>${fullName}</strong>,`,
      body: 'Voici votre code de vérification à usage unique :',
      footer: 'Si vous n\'avez pas créé de compte STB, ignorez cet email.',
    });
  }

  async sendPasswordResetOtp(email: string, otp: string, fullName: string): Promise<void> {
    await this._sendOtpEmail({
      email,
      otp,
      subject: 'Réinitialisation de votre mot de passe STB',
      heading: 'Réinitialisation du mot de passe',
      intro: `Bonjour <strong>${fullName}</strong>,`,
      body: 'Voici votre code pour réinitialiser votre mot de passe :',
      footer: 'Si vous n\'avez pas demandé de réinitialisation, ignorez cet email — votre mot de passe restera inchangé.',
    });
  }

  private async _sendOtpEmail(opts: {
    email: string;
    otp: string;
    subject: string;
    heading: string;
    intro: string;
    body: string;
    footer: string;
  }): Promise<void> {
    const { email, otp, subject, heading, intro, body, footer } = opts;

    if (!process.env.SMTP_USER || !process.env.SMTP_PASS) {
      this.logger.warn(
        `[DEV MODE] Code for ${email}: ${otp}  ← configure SMTP to send real emails`,
      );
      return; // Don't throw; let the flow succeed in dev without SMTP.
    }

    try {
      await this.transporter.sendMail({
        from: `"STB ReclamApp" <${process.env.SMTP_USER}>`,
        to: email,
        subject,
        html: `
          <div style="font-family:Arial,sans-serif;max-width:520px;margin:auto;padding:32px 24px;background:#FFFFFF;border-radius:16px;box-shadow:0 4px 24px rgba(0,0,0,.08);">
            <div style="text-align:center;margin-bottom:24px;">
              <div style="display:inline-block;background:#003B7A;color:#fff;font-size:22px;font-weight:900;letter-spacing:3px;padding:12px 24px;border-radius:12px;">STB</div>
            </div>
            <h2 style="color:#003B7A;font-size:20px;margin:0 0 8px;">${heading}</h2>
            <p style="color:#374151;margin:0 0 20px;">${intro}</p>
            <p style="color:#374151;margin:0 0 16px;">${body}</p>
            <div style="font-size:42px;font-weight:900;letter-spacing:12px;color:#003B7A;text-align:center;padding:28px 16px;background:#E8F0FB;border-radius:14px;margin:0 0 20px;">
              ${otp}
            </div>
            <p style="color:#374151;margin:0 0 8px;">⏱️ Ce code expire dans <strong>5 minutes</strong>.</p>
            <p style="color:#374151;margin:0 0 20px;">⚠️ Ne partagez jamais ce code avec quiconque, y compris les agents STB.</p>
            <hr style="border:none;border-top:1px solid #E5E7EB;margin:20px 0;">
            <p style="color:#9CA3AF;font-size:12px;margin:0;">
              ${footer}<br>
              © 2026 Société Tunisienne de Banque — Tous droits réservés.
            </p>
          </div>
        `,
      });
      this.logger.log(`Email dispatched to ${email}: ${subject}`);
    } catch (err) {
      this.logger.error(`Failed to send email to ${email}`, (err as Error).message);
      throw new Error('Impossible d\'envoyer l\'email. Veuillez réessayer.');
    }
  }
}
