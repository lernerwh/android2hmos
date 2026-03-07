import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common } from '@kit.AbilityKit';
import { MediumItem, TYPE_VIDEOS, VIEW_TYPE_GRID, VIEW_TYPE_LIST,
  formatDuration, isVideoFile } from '../models/MediaModels';
import { MediaFetcher } from '../utils/MediaFetcher';
import { GalleryConfig } from '../utils/PreferencesUtil';
import { MediaGridItem } from '../components/MediaGridItem';

const DOMAIN = 0x0000;
const TAG = 'MediaPage';

interface PageParams {
  path: string;
  name: string;
}

@Entry
@Component
struct MediaPage {
  @State media: MediumItem[] = [];
  @State isLoading: boolean = true;
  @State isRefreshing: boolean = false;
  @State viewType: number = VIEW_TYPE_GRID;
  @State columnCount: number = 3;
  @State selectedItems: Set<number> = new Set();
  @State isSelectionMode: boolean = false;
  @State searchText: string = '';
  @State isSearching: boolean = false;
  private path: string = '';
  private dirName: string = '';
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    const params = router.getParams() as PageParams;
    if (params) {
      this.path = params.path || '';
      this.dirName = params.name || '';
    }
    this.loadSettings();
    this.loadMedia();
  }

  async loadSettings(): Promise<void> {
    try {
      this.viewType = await GalleryConfig.getViewType();
      this.columnCount = await GalleryConfig.getMediaColumnCount();
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to load settings: %{public}s', JSON.stringify(err));
    }
  }

  async loadMedia(): Promise<void> {
    this.isLoading = true;
    try {
      const fetcher = new MediaFetcher(this.context);
      this.media = await fetcher.getMediaForDirectory(this.path);
      this.media.sort((a, b) => b.modified - a.modified);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to load media: %{public}s', JSON.stringify(err));
    }
    this.isLoading = false;
    this.isRefreshing = false;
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

        if (this.isSearching) {
          TextInput({ placeholder: $r('app.string.search'), text: this.searchText })
            .layoutWeight(1)
            .height(40)
            .margin({ left: 12 })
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
        } else if (this.isSelectionMode) {
          Text(`${this.selectedItems.size} selected`)
            .fontSize(18)
            .fontColor('#FFFFFF')
            .layoutWeight(1)
            .margin({ left: 16 })

          Image($r('app.media.ic_public_cancel'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
            .margin({ right: 16 })
            .onClick(() => {
              this.isSelectionMode = false;
              this.selectedItems.clear();
            })

          Image($r('app.media.ic_public_share'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
            .margin({ right: 16 })

          Image($r('app.media.ic_public_delete'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
        } else {
          Text(this.dirName)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .layoutWeight(1)
            .margin({ left: 16 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Image($r('app.media.ic_public_search_filled'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
            .margin({ right: 16 })
            .onClick(() => {
              this.isSearching = true;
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
      } else if (this.getFilteredMedia().length === 0) {
        Column() {
          Text($r('app.string.no_items_found'))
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
            this.MediaListView()
          }
        }
        .onRefreshing(async () => {
          await this.loadMedia();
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
      ForEach(this.getFilteredMedia(), (item: MediumItem, index: number) => {
        GridItem() {
          MediaGridItem({
            item: item,
            isSelected: this.selectedItems.has(item.id),
            onItemClick: (medium: MediumItem) => {
              if (this.isSelectionMode) {
                this.toggleSelection(medium.id);
              } else {
                this.openMedia(medium);
              }
            },
            onItemLongPress: (medium: MediumItem) => {
              this.isSelectionMode = true;
              this.toggleSelection(medium.id);
            }
          })
        }
      }, (item: MediumItem) => `${item.path}_${item.id}`)
    }
    .columnsTemplate(Array(this.columnCount).fill('1fr').join(' '))
    .columnsGap(2)
    .rowsGap(2)
    .padding(2)
    .width('100%')
    .height('100%')
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  MediaListView() {
    List({ space: 0 }) {
      ForEach(this.getFilteredMedia(), (item: MediumItem) => {
        ListItem() {
          Row() {
            Image(item.path)
              .width(72)
              .height(72)
              .objectFit(ImageFit.Cover)
              .borderRadius(4)

            Column() {
              Text(item.name)
                .fontSize(14)
                .fontColor('#FFFFFF')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Row() {
                if (item.type === TYPE_VIDEOS) {
                  Text(formatDuration(item.videoDuration))
                    .fontSize(12)
                    .fontColor('#B3FFFFFF')
                    .margin({ right: 8 })
                }
                Text(new Date(item.modified).toLocaleDateString())
                  .fontSize(12)
                  .fontColor('#B3FFFFFF')
              }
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
          this.openMedia(item);
        })
      }, (item: MediumItem) => `${item.path}_${item.id}`)
    }
    .width('100%')
    .height('100%')
    .divider({ strokeWidth: 0.5, color: '#1FFFFFFF', startMargin: 92 })
  }

  getFilteredMedia(): MediumItem[] {
    if (this.searchText.length > 0) {
      return this.media.filter(m =>
        m.name.toLowerCase().includes(this.searchText.toLowerCase())
      );
    }
    return this.media;
  }

  toggleSelection(id: number): void {
    const newSet = new Set(this.selectedItems);
    if (newSet.has(id)) {
      newSet.delete(id);
    } else {
      newSet.add(id);
    }
    this.selectedItems = newSet;
    if (newSet.size === 0) {
      this.isSelectionMode = false;
    }
  }

  openMedia(item: MediumItem): void {
    const allPaths = this.media.map(m => m.path);
    const currentIndex = this.media.findIndex(m => m.path === item.path);

    if (item.type === TYPE_VIDEOS) {
      router.pushUrl({
        url: 'pages/VideoPlayerPage',
        params: {
          path: item.path,
          name: item.name
        }
      });
    } else {
      router.pushUrl({
        url: 'pages/ViewPagerPage',
        params: {
          currentPath: item.path,
          currentIndex: currentIndex,
          dirPath: this.path,
          dirName: this.dirName
        }
      });
    }
  }
}
