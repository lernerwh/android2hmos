import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { VIEW_TYPE_GRID, SORT_BY_DATE_MODIFIED, SORT_DESCENDING, GROUP_BY_NONE,
  IMAGES, VIDEOS, GIFS, RAWS, SVGS, PORTRAITS } from '../models/MediaModels';

const PREFS_NAME = 'gallery_prefs';

let dataPreferences: preferences.Preferences | null = null;

export async function initPreferences(context: common.UIAbilityContext): Promise<void> {
  dataPreferences = await preferences.getPreferences(context, PREFS_NAME);
}

async function getPrefs(): Promise<preferences.Preferences> {
  if (!dataPreferences) {
    throw new Error('Preferences not initialized. Call initPreferences first.');
  }
  return dataPreferences;
}

export class GalleryConfig {
  static async getShowAll(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('show_all', false) as boolean;
  }

  static async setShowAll(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('show_all', value);
    await prefs.flush();
  }

  static async getViewType(): Promise<number> {
    const prefs = await getPrefs();
    return await prefs.get('view_type', VIEW_TYPE_GRID) as number;
  }

  static async setViewType(value: number): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('view_type', value);
    await prefs.flush();
  }

  static async getSorting(): Promise<number> {
    const prefs = await getPrefs();
    return await prefs.get('sorting', SORT_BY_DATE_MODIFIED | SORT_DESCENDING) as number;
  }

  static async setSorting(value: number): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('sorting', value);
    await prefs.flush();
  }

  static async getGrouping(): Promise<number> {
    const prefs = await getPrefs();
    return await prefs.get('grouping', GROUP_BY_NONE) as number;
  }

  static async setGrouping(value: number): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('grouping', value);
    await prefs.flush();
  }

  static async getFilterMedia(): Promise<number> {
    const prefs = await getPrefs();
    return await prefs.get('filter_media', IMAGES | VIDEOS | GIFS | RAWS | SVGS | PORTRAITS) as number;
  }

  static async setFilterMedia(value: number): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('filter_media', value);
    await prefs.flush();
  }

  static async getCropThumbnails(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('crop_thumbnails', true) as boolean;
  }

  static async setCropThumbnails(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('crop_thumbnails', value);
    await prefs.flush();
  }

  static async getAnimateGifs(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('animate_gifs', false) as boolean;
  }

  static async setAnimateGifs(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('animate_gifs', value);
    await prefs.flush();
  }

  static async getAutoplayVideos(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('autoplay_videos', false) as boolean;
  }

  static async setAutoplayVideos(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('autoplay_videos', value);
    await prefs.flush();
  }

  static async getLoopVideos(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('loop_videos', false) as boolean;
  }

  static async setLoopVideos(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('loop_videos', value);
    await prefs.flush();
  }

  static async getDarkBackground(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('dark_background', true) as boolean;
  }

  static async setDarkBackground(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('dark_background', value);
    await prefs.flush();
  }

  static async getMaxBrightness(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('max_brightness', false) as boolean;
  }

  static async setMaxBrightness(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('max_brightness', value);
    await prefs.flush();
  }

  static async getShowMediaCount(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('show_media_count', true) as boolean;
  }

  static async setShowMediaCount(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('show_media_count', value);
    await prefs.flush();
  }

  static async getDeleteEmptyFolders(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('delete_empty_folders', true) as boolean;
  }

  static async setDeleteEmptyFolders(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('delete_empty_folders', value);
    await prefs.flush();
  }

  static async getUseRecycleBin(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('use_recycle_bin', true) as boolean;
  }

  static async setUseRecycleBin(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('use_recycle_bin', value);
    await prefs.flush();
  }

  static async getGridColumnCount(): Promise<number> {
    const prefs = await getPrefs();
    return await prefs.get('grid_column_count', 3) as number;
  }

  static async setGridColumnCount(value: number): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('grid_column_count', value);
    await prefs.flush();
  }

  static async getMediaColumnCount(): Promise<number> {
    const prefs = await getPrefs();
    return await prefs.get('media_column_count', 3) as number;
  }

  static async setMediaColumnCount(value: number): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('media_column_count', value);
    await prefs.flush();
  }

  static async getShowVideoDuration(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('show_video_duration', true) as boolean;
  }

  static async setShowVideoDuration(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('show_video_duration', value);
    await prefs.flush();
  }

  static async getShowRecycleBin(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('show_recycle_bin', true) as boolean;
  }

  static async setShowRecycleBin(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('show_recycle_bin', value);
    await prefs.flush();
  }

  static async getShowFavorites(): Promise<boolean> {
    const prefs = await getPrefs();
    return await prefs.get('show_favorites', true) as boolean;
  }

  static async setShowFavorites(value: boolean): Promise<void> {
    const prefs = await getPrefs();
    await prefs.put('show_favorites', value);
    await prefs.flush();
  }
}
