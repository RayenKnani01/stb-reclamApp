import {
  IsEmail,
  IsNotEmpty,
  IsString,
  Matches,
  MinLength,
} from 'class-validator';

export class RegisterDto {
  @IsString() @IsNotEmpty() cin: string;
  @IsString() @IsNotEmpty() numCompte: string;
  @IsString() @IsNotEmpty() fullName: string;
  @IsEmail() email: string;
  @IsString() @IsNotEmpty() phone: string;

  @MinLength(8, { message: 'Le mot de passe doit contenir au moins 8 caractères' })
  @Matches(/(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9])/, {
    message: 'Le mot de passe doit contenir une majuscule, un chiffre et un caractère spécial',
  })
  password: string;
}

export class LoginDto {
  @IsEmail() email: string;
  @IsString() @IsNotEmpty() password: string;
}

export class RefreshDto {
  @IsString() @IsNotEmpty() refreshToken: string;
}

export class VerifyOtpDto {
  @IsString() @IsNotEmpty() pendingId: string;
  @IsString() @IsNotEmpty() otp: string;
}

export class ResendOtpDto {
  @IsString() @IsNotEmpty() pendingId: string;
}

export class ForgotPasswordDto {
  @IsEmail() email: string;
}

export class ResetPasswordDto {
  @IsEmail() email: string;
  @IsString() @IsNotEmpty() otp: string;

  @MinLength(8, { message: 'Le mot de passe doit contenir au moins 8 caractères' })
  @Matches(/(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9])/, {
    message: 'Le mot de passe doit contenir une majuscule, un chiffre et un caractère spécial',
  })
  newPassword: string;
}
