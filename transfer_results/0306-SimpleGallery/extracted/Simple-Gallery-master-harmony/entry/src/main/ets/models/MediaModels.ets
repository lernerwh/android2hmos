// Media type constants
export const TYPE_IMAGES: number = 1;
export const TYPE_VIDEOS: number = 2;
export const TYPE_GIFS: number = 4;
export const TYPE_RAWS: number = 8;
export const TYPE_SVGS: number = 16;
export const TYPE_PORTRAITS: number = 32;

// Sort constants
export const SORT_BY_NAME: number = 1;
export const SORT_BY_DATE_MODIFIED: number = 2;
export const SORT_BY_SIZE: number = 4;
export const SORT_BY_DATE_TAKEN: number = 8;
export const SORT_BY_PATH: number = 16;
export const SORT_BY_RANDOM: number = 32;
export const SORT_DESCENDING: number = 1024;

// Group constants
export const GROUP_BY_NONE: number = 0;
export const GROUP_BY_FOLDER: number = 1;
export const GROUP_BY_DATE_TAKEN_DAILY: number = 2;
export const GROUP_BY_DATE_TAKEN_MONTHLY: number = 4;
export const GROUP_BY_FILE_TYPE: number = 8;
export const GROUP_BY_EXTENSION: number = 16;
export const GROUP_BY_LAST_MODIFIED_DAILY: number = 32;
export const GROUP_BY_LAST_MODIFIED_MONTHLY: number = 64;

// View type constants
export const VIEW_TYPE_GRID: number = 1;
export const VIEW_TYPE_LIST: number = 2;

// Special folder paths
export const FAVORITES: string = 'favorites';
export const RECYCLE_BIN: string = 'recycle_bin';

// Filter media constants
export const IMAGES: number = 1;
export const VIDEOS: number = 2;
export const GIFS: number = 4;
export const RAWS: number = 8;
export const SVGS: number = 16;
export const PORTRAITS: number = 32;

export interface MediumItem {
  id: number;
  name: string;
  path: string;
  parentPath: string;
  modified: number;
  dateTaken: number;
  size: number;
  type: number;
  videoDuration: number;
  isFavorite: boolean;
  deletedTS: number;
  mediaStoreId: number;
  gridPosition: number;
}

export interface DirectoryItem {
  id: number;
  path: string;
  thumbnail: string;
  name: string;
  mediaCount: number;
  modified: number;
  dateTaken: number;
  size: number;
  location: number;
  mediaTypes: number;
  sortValue: string;
  subfoldersCount: number;
  subfoldersMediaCount: number;
}

export interface FavoriteItem {
  id: number;
  fullPath: string;
  filename: string;
  parentPath: string;
}

export interface WidgetItem {
  id: number;
  widgetId: number;
  folderPath: string;
}

export interface DateTakenItem {
  id: number;
  fullPath: string;
  filename: string;
  parentPath: string;
  dateTaken: number;
  lastFixed: number;
  lastModified: number;
}

export interface ThumbnailSection {
  title: string;
  isSection: boolean;
}

export type ThumbnailItem = MediumItem | ThumbnailSection;

export function isMedium(item: ThumbnailItem): boolean {
  return (item as ThumbnailSection).isSection !== true;
}

export function isSection(item: ThumbnailItem): boolean {
  return (item as ThumbnailSection).isSection === true;
}

export function getMediaTypeString(type: number): string {
  switch (type) {
    case TYPE_IMAGES: return 'Image';
    case TYPE_VIDEOS: return 'Video';
    case TYPE_GIFS: return 'GIF';
    case TYPE_RAWS: return 'RAW';
    case TYPE_SVGS: return 'SVG';
    case TYPE_PORTRAITS: return 'Portrait';
    default: return 'Unknown';
  }
}

export function isVideoFile(path: string): boolean {
  const ext = path.substring(path.lastIndexOf('.')).toLowerCase();
  return ['.mp4', '.mkv', '.avi', '.mov', '.wmv', '.flv', '.webm', '.3gp'].includes(ext);
}

export function isImageFile(path: string): boolean {
  const ext = path.substring(path.lastIndexOf('.')).toLowerCase();
  return ['.jpg', '.jpeg', '.png', '.bmp', '.webp', '.heic', '.heif'].includes(ext);
}

export function isGifFile(path: string): boolean {
  const ext = path.substring(path.lastIndexOf('.')).toLowerCase();
  return ext === '.gif';
}

export function formatFileSize(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  if (bytes < 1024 * 1024 * 1024) return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
  return `${(bytes / (1024 * 1024 * 1024)).toFixed(2)} GB`;
}

export function formatDuration(seconds: number): string {
  const h = Math.floor(seconds / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  const s = seconds % 60;
  if (h > 0) {
    return `${h}:${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
  }
  return `${m}:${s.toString().padStart(2, '0')}`;
}

export function formatDate(timestamp: number): string {
  const date = new Date(timestamp);
  const year = date.getFullYear();
  const month = (date.getMonth() + 1).toString().padStart(2, '0');
  const day = date.getDate().toString().padStart(2, '0');
  return `${year}-${month}-${day}`;
}
