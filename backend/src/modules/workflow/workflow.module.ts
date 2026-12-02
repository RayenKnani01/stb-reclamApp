import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import {
  WorkflowEvent,
  WorkflowEventSchema,
} from './schemas/workflow-event.schema';
import { Claim, ClaimSchema } from '../claims/schemas/claim.schema';
import { WorkflowService } from './workflow.service';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: WorkflowEvent.name, schema: WorkflowEventSchema },
      { name: Claim.name, schema: ClaimSchema },
    ]),
  ],
  providers: [WorkflowService],
  exports: [WorkflowService],
})
export class WorkflowModule {}
