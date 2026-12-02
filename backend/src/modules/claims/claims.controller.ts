import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Put,
  Query,
  Req,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { ApiBearerAuth, ApiConsumes, ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import { randomUUID } from 'crypto';
import { diskStorage } from 'multer';
import { extname, join } from 'path';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { ClaimsService } from './claims.service';
import {
  CreateClaimDto,
  ListClaimsQueryDto,
  PredictClaimDto,
  RateClaimDto,
  UpdateClaimDto,
} from './dto/claim.dto';

/** Directory attachments are written to; served statically at /uploads/* (see main.ts). */
export const UPLOADS_ROOT = join(process.cwd(), 'uploads');
const ALLOWED_MIME_TYPES = ['application/pdf', 'image/jpeg', 'image/jpg', 'image/png'];
const MAX_UPLOAD_SIZE_BYTES = 10 * 1024 * 1024;

@ApiTags('claims')
@ApiBearerAuth('access-token')
@UseGuards(JwtAuthGuard)
@Controller('claims')
export class ClaimsController {
  constructor(private readonly claimsService: ClaimsService) {}

  @ApiOperation({ summary: 'Uploader une pièce jointe (PDF, JPG, PNG — max 10 Mo)' })
  @ApiConsumes('multipart/form-data')
  @Post('upload')
  @UseInterceptors(
    FileInterceptor('file', {
      storage: diskStorage({
        destination: UPLOADS_ROOT,
        filename: (_req, file, cb) => cb(null, `${randomUUID()}${extname(file.originalname)}`),
      }),
      limits: { fileSize: MAX_UPLOAD_SIZE_BYTES },
      fileFilter: (_req, file, cb) => {
        if (!ALLOWED_MIME_TYPES.includes(file.mimetype)) {
          cb(new BadRequestException('Type de fichier non autorisé (PDF, JPG, PNG uniquement)'), false);
          return;
        }
        cb(null, true);
      },
    }),
  )
  upload(@UploadedFile() file: Express.Multer.File) {
    if (!file) throw new BadRequestException('Aucun fichier reçu');
    return {
      filename: file.originalname,
      url: `/uploads/${file.filename}`,
      mimeType: file.mimetype,
      sizeBytes: file.size,
    };
  }

  @ApiOperation({ summary: 'Lister les réclamations de l\'utilisateur connecté (paginé)' })
  @Get()
  list(@Req() req: any, @Query() query: ListClaimsQueryDto) {
    return this.claimsService.list(req.user.userId, query);
  }

  @ApiOperation({ summary: 'Soumettre une nouvelle réclamation' })
  @ApiResponse({ status: 201, description: 'Réclamation créée avec numéro de référence STB-YYYYMMDD-XXXX' })
  @Post()
  create(@Req() req: any, @Body() dto: CreateClaimDto) {
    return this.claimsService.create(req.user.userId, dto);
  }

  @ApiOperation({ summary: 'Prédire la catégorie et priorité via le service IA' })
  @Post('predict')
  predict(@Body() dto: PredictClaimDto) {
    return this.claimsService.predict(dto);
  }

  @ApiOperation({ summary: 'Détail d\'une réclamation par ID' })
  @Get(':id')
  findOne(@Req() req: any, @Param('id') id: string) {
    return this.claimsService.findOne(req.user.userId, req.user.role, id);
  }

  @ApiOperation({ summary: 'Historique complet du workflow d\'une réclamation' })
  @Get(':id/workflow')
  workflow(@Param('id') id: string) {
    return this.claimsService.workflow(id);
  }

  @ApiOperation({ summary: 'Évaluer une réclamation résolue (1-5 étoiles)' })
  @Patch(':id/rate')
  rate(@Req() req: any, @Param('id') id: string, @Body() dto: RateClaimDto) {
    return this.claimsService.rate(req.user.userId, id, dto);
  }

  @ApiOperation({ summary: 'Mettre à jour une réclamation en attente' })
  @Put(':id')
  update(@Req() req: any, @Param('id') id: string, @Body() dto: UpdateClaimDto) {
    return this.claimsService.updateClaim(req.user.userId, id, dto);
  }

  @ApiOperation({ summary: 'Supprimer une réclamation en attente' })
  @Delete(':id')
  delete(@Req() req: any, @Param('id') id: string) {
    return this.claimsService.deleteClaim(req.user.userId, id);
  }
}
