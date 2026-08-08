import { Module } from '@nestjs/common';
import { MqttController } from './mqtt.controller';
import { MQTTService } from './mqtt.service';

import { FiretrucksModule } from 'src/data/domains/firetrucks/firetrucks.module';
import { FirefightersModule } from 'src/data/domains/firefighters/firefighters.module';

@Module({
  imports: [FirefightersModule, FiretrucksModule],
  controllers: [MqttController],
  providers: [MQTTService],
})
export class MqttModule {}
