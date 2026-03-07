import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { dataSharePredicates } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { DirectoryItem, MediumItem, TYPE_IMAGES, TYPE_VIDEOS, TYPE_GIFS,
  isGifFile, isVideoFile } from '../models/MediaModels';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const TAG = 'MediaFetcher';

export class MediaFetcher {
  private context: common.UIAbilityContext;
  private phAccessHelper: photoAccessHelper.PhotoAccessHelper;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
    this.phAccessHelper = photoAccessHelper.getPhotoAccessHelper(context);
  }

  async getDirectories(): Promise<DirectoryItem[]> {
    const directories: Map<string, DirectoryItem> = new Map();

    try {
      const fetchOptions: photoAccessHelper.FetchOptions = {
        fetchColumns: [
          photoAccessHelper.PhotoKeys.URI,
          photoAccessHelper.PhotoKeys.DISPLAY_NAME,
          photoAccessHelper.PhotoKeys.DATE_MODIFIED,
          photoAccessHelper.PhotoKeys.DATE_ADDED,
          photoAccessHelper.PhotoKeys.SIZE,
          photoAccessHelper.PhotoKeys.PHOTO_TYPE,
          photoAccessHelper.PhotoKeys.DURATION,
          photoAccessHelper.PhotoKeys.TITLE,
        ],
        predicates: new dataSharePredicates.DataSharePredicates()
      };

      const fetchResult = await this.phAccessHelper.getAssets(fetchOptions);
      const count = fetchResult.getCount();

      if (count <= 0) {
        fetchResult.close();
        return [];
      }

      const assets = await fetchResult.getAllObjects();
      for (const asset of assets) {
        const uri = asset.uri;
        const displayName = asset.displayName;
        const parentPath = this.getParentPath(uri);
        const dirName = this.getDirName(parentPath);

        if (directories.has(parentPath)) {
          const dir = directories.get(parentPath)!;
          dir.mediaCount++;
          dir.size += asset.get(photoAccessHelper.PhotoKeys.SIZE) as number || 0;
          const modified = asset.get(photoAccessHelper.PhotoKeys.DATE_MODIFIED) as number || 0;
          if (modified > dir.modified) {
            dir.modified = modified;
            dir.thumbnail = uri;
          }
          const photoType = asset.get(photoAccessHelper.PhotoKeys.PHOTO_TYPE) as number;
          if (photoType === photoAccessHelper.PhotoType.IMAGE) {
            dir.mediaTypes |= 1;
          } else if (photoType === photoAccessHelper.PhotoType.VIDEO) {
            dir.mediaTypes |= 2;
          }
        } else {
          const modified = asset.get(photoAccessHelper.PhotoKeys.DATE_MODIFIED) as number || 0;
          const size = asset.get(photoAccessHelper.PhotoKeys.SIZE) as number || 0;
          const photoType = asset.get(photoAccessHelper.PhotoKeys.PHOTO_TYPE) as number;
          let mediaTypes = 0;
          if (photoType === photoAccessHelper.PhotoType.IMAGE) {
            mediaTypes = 1;
          } else if (photoType === photoAccessHelper.PhotoType.VIDEO) {
            mediaTypes = 2;
          }

          directories.set(parentPath, {
            id: directories.size,
            path: parentPath,
            thumbnail: uri,
            name: dirName,
            mediaCount: 1,
            modified: modified,
            dateTaken: modified,
            size: size,
            location: 0,
            mediaTypes: mediaTypes,
            sortValue: '',
            subfoldersCount: 0,
            subfoldersMediaCount: 0
          });
        }
      }
      fetchResult.close();
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to get directories: %{public}s', JSON.stringify(err));
    }

    return Array.from(directories.values());
  }

  async getMediaForDirectory(directoryPath: string): Promise<MediumItem[]> {
    const media: MediumItem[] = [];

    try {
      const fetchOptions: photoAccessHelper.FetchOptions = {
        fetchColumns: [
          photoAccessHelper.PhotoKeys.URI,
          photoAccessHelper.PhotoKeys.DISPLAY_NAME,
          photoAccessHelper.PhotoKeys.DATE_MODIFIED,
          photoAccessHelper.PhotoKeys.DATE_ADDED,
          photoAccessHelper.PhotoKeys.SIZE,
          photoAccessHelper.PhotoKeys.PHOTO_TYPE,
          photoAccessHelper.PhotoKeys.DURATION,
          photoAccessHelper.PhotoKeys.TITLE,
          photoAccessHelper.PhotoKeys.WIDTH,
          photoAccessHelper.PhotoKeys.HEIGHT,
        ],
        predicates: new dataSharePredicates.DataSharePredicates()
      };

      const fetchResult = await this.phAccessHelper.getAssets(fetchOptions);
      const count = fetchResult.getCount();

      if (count <= 0) {
        fetchResult.close();
        return [];
      }

      const assets = await fetchResult.getAllObjects();
      let id = 0;
      for (const asset of assets) {
        const uri = asset.uri;
        const parentPath = this.getParentPath(uri);

        if (directoryPath !== '' && parentPath !== directoryPath) {
          continue;
        }

        const displayName = asset.displayName;
        const modified = asset.get(photoAccessHelper.PhotoKeys.DATE_MODIFIED) as number || 0;
        const size = asset.get(photoAccessHelper.PhotoKeys.SIZE) as number || 0;
        const photoType = asset.get(photoAccessHelper.PhotoKeys.PHOTO_TYPE) as number;
        const duration = asset.get(photoAccessHelper.PhotoKeys.DURATION) as number || 0;

        let mediaType = TYPE_IMAGES;
        if (photoType === photoAccessHelper.PhotoType.VIDEO) {
          mediaType = TYPE_VIDEOS;
        } else if (isGifFile(displayName)) {
          mediaType = TYPE_GIFS;
        }

        media.push({
          id: id++,
          name: displayName,
          path: uri,
          parentPath: parentPath,
          modified: modified * 1000,
          dateTaken: modified * 1000,
          size: size,
          type: mediaType,
          videoDuration: Math.floor(duration / 1000),
          isFavorite: false,
          deletedTS: 0,
          mediaStoreId: 0,
          gridPosition: 0
        });
      }
      fetchResult.close();
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to get media: %{public}s', JSON.stringify(err));
    }

    return media;
  }

  async getAllMedia(): Promise<MediumItem[]> {
    return this.getMediaForDirectory('');
  }

  async searchMedia(query: string): Promise<MediumItem[]> {
    const allMedia = await this.getAllMedia();
    const lowerQuery = query.toLowerCase();
    return allMedia.filter(item => item.name.toLowerCase().includes(lowerQuery));
  }

  private getParentPath(uri: string): string {
    const parts = uri.split('/');
    if (parts.length >= 2) {
      parts.pop();
      return parts.join('/');
    }
    return uri;
  }

  private getDirName(path: string): string {
    const parts = path.split('/');
    return parts[parts.length - 1] || 'Unknown';
  }
}
