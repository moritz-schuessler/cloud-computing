import { Inject } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { drizzle, PostgresJsDatabase } from 'drizzle-orm/postgres-js';
import postgres = require('postgres');

import * as schema from 'src/data/shared/schema';

export const DRIZZLE_PROVIDER = 'DRIZZLE_PROVIDER';

export const InjectDb = () => Inject(DRIZZLE_PROVIDER);

const drizzleProvider = {
  provide: DRIZZLE_PROVIDER,
  useFactory: (configService: ConfigService) => {
    const client = postgres(configService.getOrThrow('DATABASE_URL'), {
      max: 20,
    });

    return drizzle(client, { schema });
  },
  inject: [ConfigService],
};

type Database = PostgresJsDatabase<typeof schema>;

export { drizzleProvider };
export { type Database };
