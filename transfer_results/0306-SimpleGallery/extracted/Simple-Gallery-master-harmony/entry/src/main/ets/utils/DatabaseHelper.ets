import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { MediumItem, DirectoryItem, FavoriteItem } from '../models/MediaModels';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const TAG = 'DatabaseHelper';
const DB_NAME = 'gallery.db';

const STORE_CONFIG: relationalStore.StoreConfig = {
  name: DB_NAME,
  securityLevel: relationalStore.SecurityLevel.S1
};

const CREATE_MEDIA_TABLE = `CREATE TABLE IF NOT EXISTS media (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  filename TEXT NOT NULL,
  full_path TEXT NOT NULL UNIQUE,
  parent_path TEXT NOT NULL,
  last_modified INTEGER NOT NULL DEFAULT 0,
  date_taken INTEGER NOT NULL DEFAULT 0,
  size INTEGER NOT NULL DEFAULT 0,
  type INTEGER NOT NULL DEFAULT 0,
  video_duration INTEGER NOT NULL DEFAULT 0,
  is_favorite INTEGER NOT NULL DEFAULT 0,
  deleted_ts INTEGER NOT NULL DEFAULT 0,
  media_store_id INTEGER NOT NULL DEFAULT 0
)`;

const CREATE_DIRECTORIES_TABLE = `CREATE TABLE IF NOT EXISTS directories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  path TEXT NOT NULL UNIQUE,
  thumbnail TEXT NOT NULL DEFAULT '',
  filename TEXT NOT NULL DEFAULT '',
  media_count INTEGER NOT NULL DEFAULT 0,
  last_modified INTEGER NOT NULL DEFAULT 0,
  date_taken INTEGER NOT NULL DEFAULT 0,
  size INTEGER NOT NULL DEFAULT 0,
  location INTEGER NOT NULL DEFAULT 0,
  media_types INTEGER NOT NULL DEFAULT 0,
  sort_value TEXT NOT NULL DEFAULT ''
)`;

const CREATE_FAVORITES_TABLE = `CREATE TABLE IF NOT EXISTS favorites (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  full_path TEXT NOT NULL UNIQUE,
  filename TEXT NOT NULL DEFAULT '',
  parent_path TEXT NOT NULL DEFAULT ''
)`;

const CREATE_WIDGETS_TABLE = `CREATE TABLE IF NOT EXISTS widgets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  widget_id INTEGER NOT NULL UNIQUE,
  folder_path TEXT NOT NULL DEFAULT ''
)`;

let rdbStore: relationalStore.RdbStore | null = null;

export async function initDatabase(context: common.UIAbilityContext): Promise<void> {
  try {
    rdbStore = await relationalStore.getRdbStore(context, STORE_CONFIG);
    await rdbStore.executeSql(CREATE_MEDIA_TABLE);
    await rdbStore.executeSql(CREATE_DIRECTORIES_TABLE);
    await rdbStore.executeSql(CREATE_FAVORITES_TABLE);
    await rdbStore.executeSql(CREATE_WIDGETS_TABLE);
    hilog.info(DOMAIN, TAG, 'Database initialized successfully');
  } catch (err) {
    hilog.error(DOMAIN, TAG, 'Failed to init database: %{public}s', JSON.stringify(err));
  }
}

function getStore(): relationalStore.RdbStore {
  if (!rdbStore) {
    throw new Error('Database not initialized');
  }
  return rdbStore;
}

export class MediaDao {
  static async insertMedia(item: MediumItem): Promise<void> {
    try {
      const store = getStore();
      const valuesBucket: relationalStore.ValuesBucket = {
        'filename': item.name,
        'full_path': item.path,
        'parent_path': item.parentPath,
        'last_modified': item.modified,
        'date_taken': item.dateTaken,
        'size': item.size,
        'type': item.type,
        'video_duration': item.videoDuration,
        'is_favorite': item.isFavorite ? 1 : 0,
        'deleted_ts': item.deletedTS,
        'media_store_id': item.mediaStoreId
      };
      await store.insert('media', valuesBucket);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to insert media: %{public}s', JSON.stringify(err));
    }
  }

  static async getAllMedia(): Promise<MediumItem[]> {
    try {
      const store = getStore();
      const predicates = new relationalStore.RdbPredicates('media');
      const resultSet = await store.query(predicates);
      const items: MediumItem[] = [];

      while (resultSet.goToNextRow()) {
        items.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          name: resultSet.getString(resultSet.getColumnIndex('filename')),
          path: resultSet.getString(resultSet.getColumnIndex('full_path')),
          parentPath: resultSet.getString(resultSet.getColumnIndex('parent_path')),
          modified: resultSet.getLong(resultSet.getColumnIndex('last_modified')),
          dateTaken: resultSet.getLong(resultSet.getColumnIndex('date_taken')),
          size: resultSet.getLong(resultSet.getColumnIndex('size')),
          type: resultSet.getLong(resultSet.getColumnIndex('type')),
          videoDuration: resultSet.getLong(resultSet.getColumnIndex('video_duration')),
          isFavorite: resultSet.getLong(resultSet.getColumnIndex('is_favorite')) === 1,
          deletedTS: resultSet.getLong(resultSet.getColumnIndex('deleted_ts')),
          mediaStoreId: resultSet.getLong(resultSet.getColumnIndex('media_store_id')),
          gridPosition: 0
        });
      }
      resultSet.close();
      return items;
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to get all media: %{public}s', JSON.stringify(err));
      return [];
    }
  }

  static async deleteMedia(path: string): Promise<void> {
    try {
      const store = getStore();
      const predicates = new relationalStore.RdbPredicates('media');
      predicates.equalTo('full_path', path);
      await store.delete(predicates);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to delete media: %{public}s', JSON.stringify(err));
    }
  }

  static async updateFavorite(path: string, isFavorite: boolean): Promise<void> {
    try {
      const store = getStore();
      const predicates = new relationalStore.RdbPredicates('media');
      predicates.equalTo('full_path', path);
      const valuesBucket: relationalStore.ValuesBucket = {
        'is_favorite': isFavorite ? 1 : 0
      };
      await store.update(valuesBucket, predicates);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to update favorite: %{public}s', JSON.stringify(err));
    }
  }
}

export class FavoritesDao {
  static async addFavorite(path: string, filename: string, parentPath: string): Promise<void> {
    try {
      const store = getStore();
      const valuesBucket: relationalStore.ValuesBucket = {
        'full_path': path,
        'filename': filename,
        'parent_path': parentPath
      };
      await store.insert('favorites', valuesBucket);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to add favorite: %{public}s', JSON.stringify(err));
    }
  }

  static async removeFavorite(path: string): Promise<void> {
    try {
      const store = getStore();
      const predicates = new relationalStore.RdbPredicates('favorites');
      predicates.equalTo('full_path', path);
      await store.delete(predicates);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to remove favorite: %{public}s', JSON.stringify(err));
    }
  }

  static async getAllFavorites(): Promise<FavoriteItem[]> {
    try {
      const store = getStore();
      const predicates = new relationalStore.RdbPredicates('favorites');
      const resultSet = await store.query(predicates);
      const items: FavoriteItem[] = [];

      while (resultSet.goToNextRow()) {
        items.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          fullPath: resultSet.getString(resultSet.getColumnIndex('full_path')),
          filename: resultSet.getString(resultSet.getColumnIndex('filename')),
          parentPath: resultSet.getString(resultSet.getColumnIndex('parent_path'))
        });
      }
      resultSet.close();
      return items;
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to get favorites: %{public}s', JSON.stringify(err));
      return [];
    }
  }

  static async isFavorite(path: string): Promise<boolean> {
    try {
      const store = getStore();
      const predicates = new relationalStore.RdbPredicates('favorites');
      predicates.equalTo('full_path', path);
      const resultSet = await store.query(predicates);
      const count = resultSet.rowCount;
      resultSet.close();
      return count > 0;
    } catch (err) {
      return false;
    }
  }
}

export class DirectoryDao {
  static async insertDirectory(item: DirectoryItem): Promise<void> {
    try {
      const store = getStore();
      const valuesBucket: relationalStore.ValuesBucket = {
        'path': item.path,
        'thumbnail': item.thumbnail,
        'filename': item.name,
        'media_count': item.mediaCount,
        'last_modified': item.modified,
        'date_taken': item.dateTaken,
        'size': item.size,
        'location': item.location,
        'media_types': item.mediaTypes,
        'sort_value': item.sortValue
      };
      await store.insert('directories', valuesBucket);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to insert directory: %{public}s', JSON.stringify(err));
    }
  }

  static async deleteDirectory(path: string): Promise<void> {
    try {
      const store = getStore();
      const predicates = new relationalStore.RdbPredicates('directories');
      predicates.equalTo('path', path);
      await store.delete(predicates);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to delete directory: %{public}s', JSON.stringify(err));
    }
  }
}
