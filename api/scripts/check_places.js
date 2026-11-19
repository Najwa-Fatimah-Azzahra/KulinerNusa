require('dotenv').config();
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const total = await prisma.place.count();
  const byCity = await prisma.place.groupBy({
    by: ['city'],
    _count: { id: true },
  });
  const byType = await prisma.place.groupBy({
    by: ['type'],
    _count: { id: true },
  });

  console.log('TOTAL_PLACES:', total);
  console.log('BY_CITY:', JSON.stringify(byCity, null, 2));
  console.log('BY_TYPE:', JSON.stringify(byType, null, 2));
}

main()
  .catch(console.error)
  .finally(() => prisma.$disconnect());
