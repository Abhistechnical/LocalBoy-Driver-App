import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { DriverService } from './driver.service';
import { DriverController } from './driver.controller';
import { Booking } from '../entities/booking.entity';
import { Itinerary } from '../entities/itinerary.entity';
import { User } from '../entities/user.entity';

@Module({
    imports: [TypeOrmModule.forFeature([Booking, Itinerary, User])],
    controllers: [DriverController],
    providers: [DriverService],
})
export class DriverModule { }
