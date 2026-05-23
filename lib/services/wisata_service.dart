import '../models/wisata_model.dart';
import 'database_service.dart';

class WisataService {
  Future<List<WisataModel>> getWisata({
    String keyword = '',
    String category = 'Semua',
  }) async {
    final db = await DatabaseService.instance.database;

    String where = '';
    List<dynamic> args = [];

    if (keyword.isNotEmpty && category != 'Semua') {
      where = 'name LIKE ? AND category = ?';
      args = ['%$keyword%', category];
    } else if (keyword.isNotEmpty) {
      where = 'name LIKE ?';
      args = ['%$keyword%'];
    } else if (category != 'Semua') {
      where = 'category = ?';
      args = [category];
    }

    final result = await db.query(
      'wisata',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'name ASC',
    );

    return result.map((e) => WisataModel.fromMap(e)).toList();
  }

  Future<bool> isFavorite(int userId, int wisataId) async {
    final db = await DatabaseService.instance.database;

    final result = await db.query(
      'favorites',
      where: 'user_id = ? AND wisata_id = ?',
      whereArgs: [userId, wisataId],
    );

    return result.isNotEmpty;
  }

  Future<void> toggleFavorite(int userId, int wisataId) async {
    final db = await DatabaseService.instance.database;

    final favorite = await isFavorite(userId, wisataId);

    if (favorite) {
      await db.delete(
        'favorites',
        where: 'user_id = ? AND wisata_id = ?',
        whereArgs: [userId, wisataId],
      );
    } else {
      await db.insert('favorites', {
        'user_id': userId,
        'wisata_id': wisataId,
      });
    }
  }

  Future<void> addPointToUser(int userId, int point) async {
    final db = await DatabaseService.instance.database;

    await db.rawUpdate(
      'UPDATE users SET point = point + ? WHERE id = ?',
      [point, userId],
    );
  }

  Future<int> getUserPoint(int userId) async {
    final db = await DatabaseService.instance.database;

    final result = await db.query(
      'users',
      columns: ['point'],
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (result.isEmpty) return 0;
    return result.first['point'] as int;
  }
}