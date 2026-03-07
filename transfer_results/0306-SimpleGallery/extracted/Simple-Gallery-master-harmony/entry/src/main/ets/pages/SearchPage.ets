import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common } from '@kit.AbilityKit';
import { MediumItem, TYPE_VIDEOS, formatDuration } from '../models/MediaModels';
import { MediaFetcher } from '../utils/MediaFetcher';

const DOMAIN = 0x0000;
const TAG = 'SearchPage';

@Entry
@Component
struct SearchPage {
  @State searchText: string = '';
  @State results: MediumItem[] = [];
  @State isLoading: boolean = false;
  @State hasSearched: boolean = false;
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  private searchTimer: number = -1;

  build() {
    Column() {
      // Search bar
      Row() {
        Image($r('app.media.ic_public_arrow_left'))
          .width(24)
          .height(24)
          .fillColor('#FFFFFF')
          .onClick(() => {
            router.back();
          })

        TextInput({ placeholder: $r('app.string.search'), text: this.searchText })
          .layoutWeight(1)
          .height(40)
          .margin({ left: 12 })
          .onChange((value: string) => {
            this.searchText = value;
            this.debounceSearch();
          })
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
      } else if (this.hasSearched && this.results.length === 0) {
        Column() {
          Text($r('app.string.no_items_found'))
            .fontSize(16)
            .fontColor('#B3FFFFFF')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Grid() {
          ForEach(this.results, (item: MediumItem) => {
            GridItem() {
              Stack({ alignContent: Alignment.BottomStart }) {
                Image(item.path)
                  .width('100%')
                  .aspectRatio(1)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(2)

                if (item.type === TYPE_VIDEOS) {
                  Text(formatDuration(item.videoDuration))
                    .fontSize(10)
                    .fontColor(Color.White)
                    .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                    .backgroundColor('#66000000')
                    .borderRadius(4)
                    .margin(4)
                }
              }
            }
            .onClick(() => {
              if (item.type === TYPE_VIDEOS) {
                router.pushUrl({
                  url: 'pages/VideoPlayerPage',
                  params: { path: item.path, name: item.name }
                });
              } else {
                router.pushUrl({
                  url: 'pages/ViewPagerPage',
                  params: {
                    currentPath: item.path,
                    currentIndex: 0,
                    dirPath: '',
                    dirName: ''
                  }
                });
              }
            })
          }, (item: MediumItem) => `${item.path}_${item.id}`)
        }
        .columnsTemplate('1fr 1fr 1fr')
        .columnsGap(2)
        .rowsGap(2)
        .padding(2)
        .width('100%')
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF1B1B1B')
  }

  debounceSearch(): void {
    if (this.searchTimer >= 0) {
      clearTimeout(this.searchTimer);
    }
    this.searchTimer = setTimeout(async () => {
      await this.performSearch();
    }, 300);
  }

  async performSearch(): Promise<void> {
    if (this.searchText.length === 0) {
      this.results = [];
      this.hasSearched = false;
      return;
    }

    this.isLoading = true;
    this.hasSearched = true;
    try {
      const fetcher = new MediaFetcher(this.context);
      this.results = await fetcher.searchMedia(this.searchText);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Search failed: %{public}s', JSON.stringify(err));
    }
    this.isLoading = false;
  }
}
