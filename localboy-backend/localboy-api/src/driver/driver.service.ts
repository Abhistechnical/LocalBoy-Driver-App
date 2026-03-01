import {
    Injectable,
    BadRequestException,
    NotFoundException,
    ConflictException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Booking } from '../entities/booking.entity';
import { Itinerary } from '../entities/itinerary.entity';
import { User } from '../entities/user.entity';

@Injectable()
export class DriverService {
    constructor(
        @InjectRepository(Booking)
        private bookingsRepository: Repository<Booking>,
        @InjectRepository(Itinerary)
        private itinerariesRepository: Repository<Itinerary>,
        @InjectRepository(User)
        private usersRepository: Repository<User>,
    ) { }

    async acceptRide(driverId: string, bookingCode: string) {
        const booking = await this.bookingsRepository.findOne({
            where: { booking_code: bookingCode },
        });

        if (!booking) {
            throw new NotFoundException(
                `Booking with code ${bookingCode} not found`,
            );
        }

        if (booking.driver_id) {
            throw new ConflictException('This ride has already been accepted by a driver');
        }

        if (booking.status !== 'confirmed') {
            throw new BadRequestException(
                `Cannot accept ride with status: ${booking.status}`,
            );
        }

        booking.driver_id = driverId;
        booking.status = 'accepted';

        return this.bookingsRepository.save(booking);
    }

    async getMyRides(driverId: string) {
        return this.bookingsRepository.find({
            where: { driver_id: driverId },
            relations: ['user'],
            order: { created_at: 'DESC' },
        });
    }

    async getRideDetails(rideId: string) {
        const booking = await this.bookingsRepository.findOne({
            where: { id: rideId },
            relations: ['user'],
        });

        if (!booking) {
            throw new NotFoundException('Ride not found');
        }

        const itinerary = await this.itinerariesRepository
            .createQueryBuilder('itinerary')
            .leftJoinAndSelect('itinerary.poi', 'poi')
            .where('itinerary.booking_id = :bookingId', { bookingId: rideId })
            .orderBy('itinerary.stop_order', 'ASC')
            .getMany();

        return {
            ...booking,
            itinerary,
        };
    }

    async updateRideStatus(
        driverId: string,
        rideId: string,
        status: string,
    ) {
        const validStatuses = ['in_progress', 'completed'];
        if (!validStatuses.includes(status)) {
            throw new BadRequestException(
                `Invalid status. Must be one of: ${validStatuses.join(', ')}`,
            );
        }

        const booking = await this.bookingsRepository.findOne({
            where: { id: rideId, driver_id: driverId },
        });

        if (!booking) {
            throw new NotFoundException('Ride not found or not assigned to you');
        }

        booking.status = status;
        return this.bookingsRepository.save(booking);
    }
}
