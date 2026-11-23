const { PrismaClient } = require('@prisma/client');
const p = new PrismaClient();
async function main() {
  const result = await p.place.deleteMany({
    where: { name: { contains: '[Contoh]' } }
  });
  console.log('Deleted:', result.count, 'places');
  await p.$disconnect();
}
main().catch(e => { console.error(e); p.$disconnect(); process.exit(1); });
