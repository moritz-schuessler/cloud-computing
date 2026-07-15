import { InferSelectModel, relations } from 'drizzle-orm';
import { integer, pgTable, text } from 'drizzle-orm/pg-core';
import { stations } from './stations';
import { incidents } from './incidents';
import { crews } from './crews';

const firetrucks = pgTable('firetrucks', {
  id: text('id')
    .primaryKey()
    .$defaultFn(() => crypto.randomUUID()),
  radioIdentification: text('radio_id').notNull(),
  seats: integer('seats').notNull(),
  stationId: text('station_id').notNull(),
  activeIncident: text('active_incident'),
});

const firetrucksRelations = relations(firetrucks, ({ one }) => ({
  station: one(stations, {
    fields: [firetrucks.stationId],
    references: [stations.id],
  }),
  incident: one(incidents, {
    fields: [firetrucks.activeIncident],
    references: [incidents.id],
  }),
  crew: one(crews),
}));

type FiretruckEntity = InferSelectModel<typeof firetrucks>;

export { firetrucks, firetrucksRelations };
export { type FiretruckEntity };
