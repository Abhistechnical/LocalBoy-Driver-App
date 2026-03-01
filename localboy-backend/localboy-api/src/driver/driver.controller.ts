import {
    Controller,
    Get,
    Post,
    Patch,
    Body,
    Param,
    UseGuards,
    Request,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { Request as ExpressRequest } from 'express';
import { DriverService } from './driver.service';

@Controller('driver')
export class DriverController {
    constructor(private driverService: DriverService) { }

    @Post('accept-ride')
    @UseGuards(AuthGuard('jwt'))
    async acceptRide(
        @Request() req: ExpressRequest & { user?: { id: string } },
        @Body() body: { booking_code: string },
    ): Promise<any> {
        const driverId = req.user?.id;
        if (!driverId) {
            throw new Error('User ID is required');
        }
        return this.driverService.acceptRide(driverId, body.booking_code);
    }

    @Get('my-rides')
    @UseGuards(AuthGuard('jwt'))
    async getMyRides(
        @Request() req: ExpressRequest & { user?: { id: string } },
    ): Promise<any> {
        const driverId = req.user?.id;
        if (!driverId) {
            throw new Error('User ID is required');
        }
        return this.driverService.getMyRides(driverId);
    }

    @Get('ride/:id')
    @UseGuards(AuthGuard('jwt'))
    async getRideDetails(@Param('id') id: string) {
        return this.driverService.getRideDetails(id);
    }

    @Patch('ride/:id/status')
    @UseGuards(AuthGuard('jwt'))
    async updateRideStatus(
        @Request() req: ExpressRequest & { user?: { id: string } },
        @Param('id') id: string,
        @Body() body: { status: string },
    ): Promise<any> {
        const driverId = req.user?.id;
        if (!driverId) {
            throw new Error('User ID is required');
        }
        return this.driverService.updateRideStatus(driverId, id, body.status);
    }
}
