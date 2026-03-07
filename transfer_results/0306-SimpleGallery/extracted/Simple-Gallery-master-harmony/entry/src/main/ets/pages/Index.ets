import { router } from '@kit.ArkUI';
import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DirectoryItem, VIEW_TYPE_GRID, VIEW_TYPE_LIST } from '../models/MediaModels';
import { MediaFetcher } from '../utils/MediaFetcher';
import { GalleryConfig } from '../utils/PreferencesUtil';
import { initPreferences } from '../utils/PreferencesUtil';
import { initDatabase } from '../utils/DatabaseHelper';
import { DirectoryGridItem } from '../components/DirectoryGridItem';

const DOMAIN = 0x0000;
const TAG = 'IndexPage';

@Entry
@Component
struct Index {
  @State directories: DirectoryItem[] = [];
  @State isLoading: boolean = true;
  @State isRefreshing: boolean = false;
  @State viewType: number = VIEW_TYPE_GRID;
  @State columnCount: number = 2;
  @State showMediaCount: boolean = true;
  @State searchText: string = '';
  @State isSearching: boolean = false;
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  private mediaFetcher: MediaFetcher | null = null;

  async aboutToAppear(): Promise<void> {
    try {
      await initPreferences(this.context);
      await initDatabase(this.context);
      this.viewType = await GalleryConfig.getViewType();
      this.columnCount = await GalleryConfig.getGridColumnCount();
      this.showMediaCount = await GalleryConfig.getShowMediaCount();
      await this.requestPermissionsAndLoad();
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to initialize: %{public}s', JSON.stringify(err));
      this.isLoading = false;
    }
  }

  async requestPermissionsAndLoad(): Promise<void> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const permissions: Permissions[] = ['ohos.permission.READ_IMAGEVIDEO'];
      const result = await atManager.requestPermissionsFromUser(this.context, permissions);

      if (result.authResults[0] === 0) {
        await this.loadDirectories();
      } else {
        promptAction.showToast({ message: 'Storage permission required to browse gallery' });
        this.isLoading = false;
      }
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Permission request failed: %{public}s', JSON.stringify(err));
      this.isLoading = false;
    }
  }

  async loadDirectories(): Promise<void> {
    this.isLoading = true;
    try {
      this.mediaFetcher = new MediaFetcher(this.context);
      const dirs = await this.mediaFetcher.getDirectories();
      dirs.sort((a, b) => b.modified - a.modified);
      this.directories = dirs;
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to load directories: %{public}s', JSON.stringify(err));
    }
    this.isLoading = false;
    this.isRefreshing = false;
  }

  build() {
    Column() {
      // Toolbar
      Row() {
        if (this.isSearching) {
          TextInput({ placeholder: $r('app.string.search'), text: this.searchText })
            .layoutWeight(1)
            .height(40)
            .onChange((value: string) => {
              this.searchText = value;
            })

          Image($r('app.media.ic_public_cancel'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
            .margin({ left: 12 })
            .onClick(() => {
              this.isSearching = false;
              this.searchText = '';
            })
        } else {
          Text($r('app.string.app_launcher_name'))
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .layoutWeight(1)

          Image($r('app.media.ic_public_search_filled'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
            .margin({ right: 16 })
            .onClick(() => {
              this.isSearching = true;
            })

          Image($r('app.media.ic_public_settings'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
            .onClick(() => {
              router.pushUrl({ url: 'pages/SettingsPage' });
            })
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FF1B1B1B')

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(48)
            .height(48)
            .color('#FFE88332')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.directories.length === 0) {
        Column() {
          Text($r('app.string.no_media_found'))
            .fontSize(16)
            .fontColor('#B3FFFFFF')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Refresh({ refreshing: $$this.isRefreshing }) {
          if (this.viewType === VIEW_TYPE_GRID) {
            this.GridView()
          } else {
            this.ListView()
          }
        }
        .onRefreshing(async () => {
          await this.loadDirectories();
        })
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF1B1B1B')
  }

  @Builder
  GridView() {
    Grid() {
      ForEach(this.getFilteredDirectories(), (item: DirectoryItem, index: number) => {
        GridItem() {
          DirectoryGridItem({
            item: item,
            showMediaCount: this.showMediaCount,
            onItemClick: (dir: DirectoryItem) => {
              this.navigateToMedia(dir);
            }
          })
        }
      }, (item: DirectoryItem) => item.path)
    }
    .columnsTemplate(this.getColumnsTemplate())
    .columnsGap(2)
    .rowsGap(2)
    .padding(2)
    .width('100%')
    .height('100%')
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  ListView() {
    List({ space: 0 }) {
      ForEach(this.getFilteredDirectories(), (item: DirectoryItem) => {
        ListItem() {
          Row() {
            Image(item.thumbnail)
              .width(72)
              .height(72)
              .objectFit(ImageFit.Cover)
              .borderRadius(4)

            Column() {
              Text(item.name)
                .fontSize(15)
                .fontColor('#FFFFFF')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(`${item.mediaCount}`)
                .fontSize(13)
                .fontColor('#B3FFFFFF')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 12 })
          }
          .width('100%')
          .padding(8)
        }
        .onClick(() => {
          this.navigateToMedia(item);
        })
      }, (item: DirectoryItem) => item.path)
    }
    .width('100%')
    .height('100%')
    .divider({ strokeWidth: 0.5, color: '#1FFFFFFF', startMargin: 92 })
  }

  getFilteredDirectories(): DirectoryItem[] {
    if (this.searchText.length > 0) {
      return this.directories.filter(d =>
        d.name.toLowerCase().includes(this.searchText.toLowerCase())
      );
    }
    return this.directories;
  }

  getColumnsTemplate(): string {
    return Array(this.columnCount).fill('1fr').join(' ');
  }

  navigateToMedia(dir: DirectoryItem): void {
    router.pushUrl({
      url: 'pages/MediaPage',
      params: {
        path: dir.path,
        name: dir.name
      }
    });
  }
}
