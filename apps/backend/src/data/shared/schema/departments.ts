import { pgTable, text } from 'drizzle-orm/pg-core';
import { InferSelectModel, relations } from 'drizzle-orm';
import { stations } from './stations';

const departments = pgTable('departments', {
  id: text('id')
    .primaryKey()
    .$defaultFn(() => crypto.randomUUID()),
  name: text('name').notNull(),
});

const departmentsRelations = relations(departments, ({ many }) => ({
  stations: many(stations),
}));

type DepartmentEntity = InferSelectModel<typeof departments>;

export { departments, departmentsRelations };
export { type DepartmentEntity };
