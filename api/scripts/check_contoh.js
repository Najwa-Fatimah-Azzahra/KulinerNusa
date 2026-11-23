const { PrismaClient } = require('@prisma/client');
const p = new PrismaClient();
async function main() {
  const contoh = await p.place.findMany({
    where: { name: { contains: '[Contoh]' } },
    select: { id: true, name: true }
  });
  console.log('Count:', contoh.length);
  contoh.forEach(x => console.log(x.id, '|', x.name));
  await p.$disconnect();
}
main().catch(e => { console.error(e); p.$disconnect(); });
