import {
    Entity,
    PrimaryGeneratedColumn,
    Column,
    ManyToOne,
    JoinColumn,
    CreateDateColumn,
} from 'typeorm';
import { User } from './user.entity';

@Entity('driver_documents')
export class DriverDocument {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    user_id: string;

    @ManyToOne(() => User)
    @JoinColumn({ name: 'user_id' })
    user: User;

    @Column()
    doc_type: string; // aadhaar, dl, rc, insurance

    @Column('text')
    file_path: string;

    @Column({ nullable: true })
    original_name: string;

    @Column({ default: 'pending' })
    status: string; // pending, verified, rejected

    @CreateDateColumn()
    uploaded_at: Date;
}
