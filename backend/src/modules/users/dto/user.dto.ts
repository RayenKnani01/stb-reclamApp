import { IsBoolean, IsIn, IsOptional, IsString, MinLength } from 'class-validator';

export class UpdateProfileDto {
  @IsOptional() @IsString() fullName?: string;
  @IsOptional() @IsString() phone?: string;
}

export class ChangePasswordDto {
  @IsString() currentPassword: string;
  @IsString() @MinLength(8) newPassword: string;
}

export class UpdatePreferencesDto {
  @IsOptional() @IsBoolean() notifPush?: boolean;
  @IsOptional() @IsBoolean() notifEmail?: boolean;
  @IsOptional() @IsBoolean() notifSms?: boolean;
  @IsOptional() @IsIn(['fr', 'ar', 'en']) language?: string;
  @IsOptional() @IsBoolean() darkMode?: boolean;
}
