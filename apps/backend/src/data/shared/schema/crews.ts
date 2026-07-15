import { boolean, pgTable, text } from 'drizzle-orm/pg-core';
import { firetrucks } from './firetrucks';
import { firefighters } from './firefighters';
import { InferSelectModel, relations } from 'drizzle-orm';

const crews = pgTable('crews', {
  id: text('id')
    .primaryKey()
    .$defaultFn(() => crypto.randomUUID()),
  isLocked: boolean('is_locked'),
  firetruckId: text('firetruck_id').notNull(),
});

const crewsRelations = relations(crews, ({ one, many }) => ({
  firetruck: one(firetrucks, {
    fields: [crews.firetruckId],
    references: [firetrucks.id],
  }),
  firefighters: many(firefighters),
}));

type CrewEntity = InferSelectModel<typeof crews>;

export { crews, crewsRelations };
export { type CrewEntity };
