import { router } from '@kit.ArkUI';
import { GalleryConfig } from '../utils/PreferencesUtil';
import { VIEW_TYPE_GRID, VIEW_TYPE_LIST } from '../models/MediaModels';

@Entry
@Component
struct SettingsPage {
  @State autoplayVideos: boolean = false;
  @State loopVideos: boolean = false;
  @State animateGifs: boolean = false;
  @State maxBrightness: boolean = false;
  @State cropThumbnails: boolean = true;
  @State darkBackground: boolean = true;
  @State showMediaCount: boolean = true;
  @State deleteEmptyFolders: boolean = true;
  @State showVideoDuration: boolean = true;
  @State useRecycleBin: boolean = true;
  @State showRecycleBin: boolean = true;
  @State viewType: number = VIEW_TYPE_GRID;
  @State gridColumnCount: number = 2;
  @State mediaColumnCount: number = 3;

  async aboutToAppear(): Promise<void> {
    await this.loadSettings();
  }

  async loadSettings(): Promise<void> {
    this.autoplayVideos = await GalleryConfig.getAutoplayVideos();
    this.loopVideos = await GalleryConfig.getLoopVideos();
    this.animateGifs = await GalleryConfig.getAnimateGifs();
    this.maxBrightness = await GalleryConfig.getMaxBrightness();
    this.cropThumbnails = await GalleryConfig.getCropThumbnails();
    this.darkBackground = await GalleryConfig.getDarkBackground();
    this.showMediaCount = await GalleryConfig.getShowMediaCount();
    this.deleteEmptyFolders = await GalleryConfig.getDeleteEmptyFolders();
    this.showVideoDuration = await GalleryConfig.getShowVideoDuration();
    this.useRecycleBin = await GalleryConfig.getUseRecycleBin();
    this.showRecycleBin = await GalleryConfig.getShowRecycleBin();
    this.viewType = await GalleryConfig.getViewType();
    this.gridColumnCount = await GalleryConfig.getGridColumnCount();
    this.mediaColumnCount = await GalleryConfig.getMediaColumnCount();
  }

  build() {
    Column() {
      // Toolbar
      Row() {
        Image($r('app.media.ic_public_arrow_left'))
          .width(24)
          .height(24)
          .fillColor('#FFFFFF')
          .onClick(() => {
            router.back();
          })

        Text($r('app.string.settings'))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FF1B1B1B')

      Scroll() {
        Column() {
          // Thumbnails section
          this.SectionHeader($r('app.string.thumbnails'))

          this.SettingToggle($r('app.string.animate_gifs'), this.animateGifs, async (val: boolean) => {
            this.animateGifs = val;
            await GalleryConfig.setAnimateGifs(val);
          })

          this.SettingToggle($r('app.string.crop_thumbnails'), this.cropThumbnails, async (val: boolean) => {
            this.cropThumbnails = val;
            await GalleryConfig.setCropThumbnails(val);
          })

          this.SettingToggle($r('app.string.show_thumbnail_video_duration'), this.showVideoDuration, async (val: boolean) => {
            this.showVideoDuration = val;
            await GalleryConfig.setShowVideoDuration(val);
          })

          this.SettingToggle($r('app.string.show_media_count'), this.showMediaCount, async (val: boolean) => {
            this.showMediaCount = val;
            await GalleryConfig.setShowMediaCount(val);
          })

          Divider().color('#1FFFFFFF').margin({ top: 8, bottom: 8 })

          // Fullscreen media section
          this.SectionHeader($r('app.string.fullscreen_media'))

          this.SettingToggle($r('app.string.autoplay_videos'), this.autoplayVideos, async (val: boolean) => {
            this.autoplayVideos = val;
            await GalleryConfig.setAutoplayVideos(val);
          })

          this.SettingToggle($r('app.string.loop_videos'), this.loopVideos, async (val: boolean) => {
            this.loopVideos = val;
            await GalleryConfig.setLoopVideos(val);
          })

          this.SettingToggle($r('app.string.max_brightness'), this.maxBrightness, async (val: boolean) => {
            this.maxBrightness = val;
            await GalleryConfig.setMaxBrightness(val);
          })

          this.SettingToggle($r('app.string.black_background_at_fullscreen'), this.darkBackground, async (val: boolean) => {
            this.darkBackground = val;
            await GalleryConfig.setDarkBackground(val);
          })

          Divider().color('#1FFFFFFF').margin({ top: 8, bottom: 8 })

          // General section
          Text('General')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFE88332')
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 })

          this.SettingToggle($r('app.string.delete_empty_folders'), this.deleteEmptyFolders, async (val: boolean) => {
            this.deleteEmptyFolders = val;
            await GalleryConfig.setDeleteEmptyFolders(val);
          })

          this.SettingToggle($r('app.string.show_recycle_bin'), this.showRecycleBin, async (val: boolean) => {
            this.showRecycleBin = val;
            await GalleryConfig.setShowRecycleBin(val);
          })

          Divider().color('#1FFFFFFF').margin({ top: 8, bottom: 8 })

          // Folder management
          Text('Folder management')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFE88332')
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 })

          this.SettingItem($r('app.string.manage_included_folders'), () => {
            router.pushUrl({
              url: 'pages/ManageFoldersPage',
              params: { type: 'included' }
            });
          })

          this.SettingItem($r('app.string.manage_excluded_folders'), () => {
            router.pushUrl({
              url: 'pages/ManageFoldersPage',
              params: { type: 'excluded' }
            });
          })

          this.SettingItem($r('app.string.manage_hidden_folders'), () => {
            router.pushUrl({
              url: 'pages/ManageFoldersPage',
              params: { type: 'hidden' }
            });
          })
        }
        .width('100%')
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF1B1B1B')
  }

  @Builder
  SectionHeader(title: Resource) {
    Text(title)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor('#FFE88332')
      .width('100%')
      .padding({ left: 16, top: 16, bottom: 8 })
  }

  @Builder
  SettingToggle(title: Resource, isOn: boolean, onChange: (val: boolean) => void) {
    Row() {
      Text(title)
        .fontSize(15)
        .fontColor('#FFFFFF')
        .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .selectedColor('#FFE88332')
        .onChange((value: boolean) => {
          onChange(value);
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 10 })
  }

  @Builder
  SettingItem(title: Resource, onClick: () => void) {
    Row() {
      Text(title)
        .fontSize(15)
        .fontColor('#FFFFFF')
        .layoutWeight(1)

      Image($r('app.media.ic_public_arrow_right'))
        .width(20)
        .height(20)
        .fillColor('#66FFFFFF')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => {
      onClick();
    })
  }
}
