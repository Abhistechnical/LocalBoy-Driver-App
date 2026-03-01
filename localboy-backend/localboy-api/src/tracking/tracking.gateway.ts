import {
    WebSocketGateway,
    WebSocketServer,
    SubscribeMessage,
    OnGatewayConnection,
    OnGatewayDisconnect,
    ConnectedSocket,
    MessageBody,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';

interface LocationUpdate {
    bookingId: string;
    lat: number;
    lng: number;
    heading?: number;
}

interface JoinRoom {
    bookingId: string;
}

@WebSocketGateway({
    cors: {
        origin: '*',
    },
    namespace: '/tracking',
})
export class TrackingGateway
    implements OnGatewayConnection, OnGatewayDisconnect {
    @WebSocketServer()
    server: Server;

    private activeDrivers = new Map<string, string>(); // socketId -> bookingId

    handleConnection(client: Socket) {
        console.log(`🔌 Client connected: ${client.id}`);
    }

    handleDisconnect(client: Socket) {
        console.log(`🔌 Client disconnected: ${client.id}`);
        const bookingId = this.activeDrivers.get(client.id);
        if (bookingId) {
            this.server.to(`booking:${bookingId}`).emit('driver:disconnected', {
                timestamp: new Date().toISOString(),
            });
            this.activeDrivers.delete(client.id);
        }
    }

    @SubscribeMessage('driver:join')
    handleDriverJoin(
        @ConnectedSocket() client: Socket,
        @MessageBody() data: JoinRoom,
    ) {
        const room = `booking:${data.bookingId}`;
        void client.join(room);
        this.activeDrivers.set(client.id, data.bookingId);
        console.log(`🚗 Driver joined room: ${room}`);

        this.server.to(room).emit('driver:joined', {
            bookingId: data.bookingId,
            timestamp: new Date().toISOString(),
        });

        return { event: 'driver:join', data: { success: true } };
    }

    @SubscribeMessage('tourist:join')
    handleTouristJoin(
        @ConnectedSocket() client: Socket,
        @MessageBody() data: JoinRoom,
    ) {
        const room = `booking:${data.bookingId}`;
        void client.join(room);
        console.log(`🧳 Tourist joined room: ${room}`);

        return { event: 'tourist:join', data: { success: true } };
    }

    @SubscribeMessage('location:update')
    handleLocationUpdate(
        @ConnectedSocket() client: Socket,
        @MessageBody() data: LocationUpdate,
    ) {
        const room = `booking:${data.bookingId}`;

        // Broadcast driver's location to everyone in the room (except driver)
        client.to(room).emit('location:broadcast', {
            lat: data.lat,
            lng: data.lng,
            heading: data.heading,
            timestamp: new Date().toISOString(),
        });

        return { event: 'location:update', data: { success: true } };
    }
}
