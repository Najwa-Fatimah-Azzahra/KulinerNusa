import bcrypt from 'bcryptjs';
// CATATAN: sesuaikan nama export jika di config/database.ts bukan "prisma"
import { prisma } from '../config/database';
import { env } from '../config/env';

async function main() {
  const email = env.ADMIN_EMAIL.toLowerCase();
  const existing = await prisma.user.findUnique({ where: { email } });

  if (existing) {
    if (existing.role !== 'ADMIN') {
      await prisma.user.update({ where: { id: existing.id }, data: { role: 'ADMIN' } });
      console.log(`Akun ${email} dijadikan ADMIN.`);
    } else {
      console.log(`Akun admin ${email} sudah ada, tidak ada perubahan.`);
    }
    return;
  }

  const passwordHash = await bcrypt.hash(env.ADMIN_PASSWORD, 10);
  await prisma.user.create({
    data: { name: 'Administrator', email, passwordHash, role: 'ADMIN' },
  });
  console.log(`Akun admin dibuat: ${email}`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
