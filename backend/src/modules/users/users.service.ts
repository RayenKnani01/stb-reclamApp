import { Injectable, NotFoundException, UnauthorizedException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import * as bcrypt from 'bcrypt';
import { Model } from 'mongoose';
import { ChangePasswordDto, UpdatePreferencesDto, UpdateProfileDto } from './dto/user.dto';
import { User, UserDocument } from './schemas/user.schema';

@Injectable()
export class UsersService {
  constructor(@InjectModel(User.name) private readonly userModel: Model<UserDocument>) {}

  findByEmail(email: string) {
    return this.userModel.findOne({ email: email.toLowerCase() }).exec();
  }

  findByCin(cin: string) {
    return this.userModel.findOne({ cin }).exec();
  }

  findByNumCompte(numCompte: string) {
    return this.userModel.findOne({ numCompte }).exec();
  }

  findById(id: string) {
    return this.userModel.findById(id).exec();
  }

  create(data: Partial<User>) {
    return this.userModel.create(data);
  }

  markEmailVerified(userId: string) {
    return this.userModel
      .findByIdAndUpdate(userId, { isEmailVerified: true }, { new: true })
      .exec();
  }

  async addFcmToken(userId: string, token: string) {
    return this.userModel
      .findByIdAndUpdate(userId, { $addToSet: { fcmTokens: token } }, { new: true })
      .exec();
  }

  async getProfile(userId: string) {
    const user = await this.userModel
      .findById(userId)
      .select('-passwordHash -fcmTokens -__v')
      .lean()
      .exec();
    if (!user) throw new NotFoundException('Utilisateur non trouvé');
    return user;
  }

  async updateProfile(userId: string, dto: UpdateProfileDto) {
    const update: Partial<Pick<User, 'fullName' | 'phone'>> = {};
    if (dto.fullName !== undefined) update.fullName = dto.fullName;
    if (dto.phone !== undefined) update.phone = dto.phone;

    const user = await this.userModel
      .findByIdAndUpdate(userId, update, { new: true })
      .select('-passwordHash -fcmTokens -__v')
      .lean()
      .exec();
    if (!user) throw new NotFoundException('Utilisateur non trouvé');
    return user;
  }

  async changePassword(userId: string, dto: ChangePasswordDto) {
    const user = await this.userModel.findById(userId).exec();
    if (!user) throw new NotFoundException('Utilisateur non trouvé');

    const valid = await bcrypt.compare(dto.currentPassword, user.passwordHash);
    if (!valid) {
      throw new UnauthorizedException({
        error: 'WRONG_PASSWORD',
        message: 'Mot de passe actuel incorrect',
      });
    }

    const passwordHash = await bcrypt.hash(dto.newPassword, 12);
    await this.userModel.findByIdAndUpdate(userId, { passwordHash }).exec();
    return { message: 'Mot de passe modifié avec succès' };
  }

  /** Set a new password directly (post-OTP-verified password reset — no current password check). */
  async setPassword(userId: string, newPassword: string) {
    const passwordHash = await bcrypt.hash(newPassword, 12);
    const user = await this.userModel.findByIdAndUpdate(userId, { passwordHash }, { new: true }).exec();
    if (!user) throw new NotFoundException('Utilisateur non trouvé');
    return user;
  }

  async updatePreferences(userId: string, dto: UpdatePreferencesDto) {
    const set: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(dto)) {
      if (v !== undefined) set[`preferences.${k}`] = v;
    }

    const user = await this.userModel
      .findByIdAndUpdate(userId, { $set: set }, { new: true })
      .select('preferences')
      .lean()
      .exec();
    if (!user) throw new NotFoundException('Utilisateur non trouvé');
    return user;
  }
}
