# Firestore Schema — Coffee Membership

## Collections

### users
- `uid` (string) — Firebase Auth UID
- `nama` (string)
- `email` (string)
- `noHp` (string)
- `isMember` (bool)
- `level` (string) — membership tier
- `poin` (number)
- `xp` (number)
- `xpLevel` (number) — current XP level
- `fcmToken` (string)
- `lastNotifSeen` (Timestamp)
- `lastDailyCheckIn` (Timestamp)
- `dailyStreak` (number)
- `tanggalLahir` (Timestamp)
- `lastBirthdayClaimed` (Timestamp)
- `createdAt` (Timestamp)

### transactions
- `userId` (string)
- `outletId` (string)
- `total` (number)
- `poinDigunakan` (number)
- `metodePembayaran` (string)
- `tanggal` (Timestamp)
- `items` (array)

### notifications
- `judul` (string)
- `isi` (string)
- `tipe` (string) — `general`, `promo`, `challenge`, `event`, `birthday`, `reward_reminder`, `achievement`
- `targetType` (string) — `all_users`, `specific_user`, `membership_tier`
- `targetId` (string)
- `tier` (string)
- `aktif` (bool)
- `waktu` (Timestamp)
- `createdBy` (string)
- `personalized` (bool)

### challenges
- `judul` (string)
- `deskripsi` (string)
- `tipeChallenge` (string) — `purchase_count`, `purchase_nominal`, `visit_count`, `streak_days`
- `targetTransaksi` (number)
- `targetNominal` (number)
- `bonusPoin` (number)
- `bonusXp` (number)
- `tanggalMulai` (Timestamp)
- `tanggalSelesai` (Timestamp)
- `aktif` (bool)
- `badgeIcon` (string)
- `maxPeserta` (number)
- `createdBy` (string)
- `createdAt` (Timestamp)

### challenge_progress
- `challengeId` (string)
- `userId` (string)
- `progressValue` (number)
- `completed` (bool)
- `rewardGranted` (bool)
- `completedAt` (Timestamp)
- `updatedAt` (Timestamp)

### achievements
- `judul` (string)
- `deskripsi` (string)
- `requiredType` (string) — `purchase_count`, `xp_total`, `streak_days`, `visit_count`
- `requiredValue` (number)
- `rewardPoin` (number)
- `rewardXp` (number)
- `badgeIcon` (string)
- `urutan` (number)
- `aktif` (bool)
- `createdAt` (Timestamp)

### user_achievements
- `achievementId` (string)
- `userId` (string)
- `unlockedAt` (Timestamp)
- `rewardClaimed` (bool)

### xp_transactions
- `userId` (string)
- `xp` (number)
- `sumber` (string) — `daily_checkin`, `challenge_reward`, `achievement_reward`, `purchase_bonus`, `streak_bonus`, `subscription_bonus`
- `deskripsi` (string)
- `referenceId` (string)
- `createdAt` (Timestamp)

### daily_streaks
- `userId` (string)
- `currentStreak` (number)
- `longestStreak` (number)
- `lastVisitDate` (Timestamp)
- `visitDates` (array of Timestamp)

### user_levels (computed, no collection)
Level is computed from `users.xp` using thresholds in `UserLevelModel.xpThresholds`:
- Level 1: 0 XP
- Level 2: 100 XP
- Level 3: 250 XP
- ... up to Level 20: 17,300 XP

### outlets
- `nama` (string)
- `alamat` (string)
- `kota` (string)
- `latitude` (number)
- `longitude` (number)
- `aktif` (bool)
- `createdAt` (Timestamp)

### passport_visits
- `outletId` (string)
- `userId` (string)
- `visitedAt` (Timestamp)
- `stampNumber` (number)

### subscription_plans
- `nama` (string)
- `deskripsi` (string)
- `harga` (number)
- `durasiHari` (number)
- `fitur` (array of string)
- `level` (string)
- `aktif` (bool)
- `createdAt` (Timestamp)

### user_subscriptions
- `userId` (string)
- `planId` (string)
- `mulai` (Timestamp)
- `berakhir` (Timestamp)
- `aktif` (bool)
- `autoRenew` (bool)
- `canceledAt` (Timestamp)
- `createdAt` (Timestamp)

### promos
- `judul` (string)
- `deskripsi` (string)
- `kode` (string)
- `diskonPersen` (number)
- `minTransaksi` (number)
- `maxDiskon` (number)
- `tanggalMulai` (Timestamp)
- `tanggalSelesai` (Timestamp)
- `tersedia` (bool)
- `gambarUrl` (string)

### rewards
- `judul` (string)
- `deskripsi` (string)
- `poinDibutuhkan` (number)
- `tersedia` (bool)
- `gambarUrl` (string)

### kasir (admin)
- `nama` (string)
- `email` (string)
- `uid` (string)
- `aktif` (bool)
- `outletId` (string)
