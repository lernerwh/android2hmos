import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common } from '@kit.AbilityKit';
import { MediumItem, TYPE_VIDEOS, TYPE_IMAGES, formatDate, formatFileSize } from '../models/MediaModels';
import { MediaFetcher } from '../utils/MediaFetcher';
import { FavoritesDao } from '../utils/DatabaseHelper';

const DOMAIN = 0x0000;
const TAG = 'ViewPagerPage';

interface ViewPagerParams {
  currentPath: string;
  currentIndex: number;
  dirPath: string;
  dirName: string;
}

@Entry
@Component
struct ViewPagerPage {
  @State media: MediumItem[] = [];
  @State currentIndex: number = 0;
  @State isFullScreen: boolean = false;
  @State isFavorite: boolean = false;
  @State showDetails: boolean = false;
  private swiperController: SwiperController = new SwiperController();
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  private dirPath: string = '';

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as ViewPagerParams;
    if (params) {
      this.currentIndex = params.currentIndex || 0;
      this.dirPath = params.dirPath || '';
    }
    await this.loadMedia();
    await this.checkFavorite();
  }

  async loadMedia(): Promise<void> {
    try {
      const fetcher = new MediaFetcher(this.context);
      const allMedia = await fetcher.getMediaForDirectory(this.dirPath);
      this.media = allMedia.filter(m => m.type !== TYPE_VIDEOS);
      this.media.sort((a, b) => b.modified - a.modified);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to load media: %{public}s', JSON.stringify(err));
    }
  }

  async checkFavorite(): Promise<void> {
    if (this.media.length > 0 && this.currentIndex < this.media.length) {
      this.isFavorite = await FavoritesDao.isFavorite(this.media[this.currentIndex].path);
    }
  }

  getCurrentItem(): MediumItem | undefined {
    if (this.currentIndex >= 0 && this.currentIndex < this.media.length) {
      return this.media[this.currentIndex];
    }
    return undefined;
  }

  build() {
    Stack() {
      // Image Swiper
      if (this.media.length > 0) {
        Swiper(this.swiperController) {
          ForEach(this.media, (item: MediumItem) => {
            Column() {
              Image(item.path)
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Contain)
                .onClick(() => {
                  this.isFullScreen = !this.isFullScreen;
                })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          }, (item: MediumItem) => item.path)
        }
        .index(this.currentIndex)
        .loop(false)
        .indicator(false)
        .onChange((index: number) => {
          this.currentIndex = index;
          this.checkFavorite();
        })
        .width('100%')
        .height('100%')
      }

      // Top bar
      if (!this.isFullScreen) {
        Row() {
          Image($r('app.media.ic_public_arrow_left'))
            .width(24)
            .height(24)
            .fillColor(Color.White)
            .onClick(() => {
              router.back();
            })

          Blank()

          Image($r('app.media.ic_public_share'))
            .width(24)
            .height(24)
            .fillColor(Color.White)
            .margin({ right: 16 })
            .onClick(() => {
              promptAction.showToast({ message: 'Share' });
            })

          Image($r('app.media.ic_public_edit'))
            .width(24)
            .height(24)
            .fillColor(Color.White)
            .margin({ right: 16 })
            .onClick(() => {
              const item = this.getCurrentItem();
              if (item) {
                router.pushUrl({
                  url: 'pages/EditPage',
                  params: { path: item.path, name: item.name }
                });
              }
            })

          Image($r('app.media.ic_public_more'))
            .width(24)
            .height(24)
            .fillColor(Color.White)
            .onClick(() => {
              this.showDetails = !this.showDetails;
            })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#CC000000', 0.0], ['#00000000', 1.0]]
        })
        .position({ x: 0, y: 0 })
      }

      // Bottom actions bar
      if (!this.isFullScreen) {
        Row() {
          Column() {
            Image(this.isFavorite ?
              $r('app.media.ic_public_favor_filled') :
              $r('app.media.ic_public_favor'))
              .width(24)
              .height(24)
              .fillColor(this.isFavorite ? '#FFE88332' : Color.White)

            Text($r('app.string.toggle_favorite'))
              .fontSize(10)
              .fontColor(Color.White)
              .margin({ top: 4 })
          }
          .onClick(async () => {
            const item = this.getCurrentItem();
            if (item) {
              if (this.isFavorite) {
                await FavoritesDao.removeFavorite(item.path);
              } else {
                await FavoritesDao.addFavorite(item.path, item.name, item.parentPath);
              }
              this.isFavorite = !this.isFavorite;
            }
          })
          .layoutWeight(1)

          Column() {
            Image($r('app.media.ic_public_edit'))
              .width(24)
              .height(24)
              .fillColor(Color.White)

            Text($r('app.string.edit'))
              .fontSize(10)
              .fontColor(Color.White)
              .margin({ top: 4 })
          }
          .onClick(() => {
            const item = this.getCurrentItem();
            if (item) {
              router.pushUrl({
                url: 'pages/EditPage',
                params: { path: item.path, name: item.name }
              });
            }
          })
          .layoutWeight(1)

          Column() {
            Image($r('app.media.ic_public_share'))
              .width(24)
              .height(24)
              .fillColor(Color.White)

            Text($r('app.string.share'))
              .fontSize(10)
              .fontColor(Color.White)
              .margin({ top: 4 })
          }
          .onClick(() => {
            promptAction.showToast({ message: 'Share' });
          })
          .layoutWeight(1)

          Column() {
            Image($r('app.media.ic_public_delete'))
              .width(24)
              .height(24)
              .fillColor(Color.White)

            Text($r('app.string.delete'))
              .fontSize(10)
              .fontColor(Color.White)
              .margin({ top: 4 })
          }
          .onClick(() => {
            this.showDeleteConfirm();
          })
          .layoutWeight(1)
        }
        .width('100%')
        .height(64)
        .padding({ left: 8, right: 8 })
        .linearGradient({
          direction: GradientDirection.Top,
          colors: [['#CC000000', 0.0], ['#00000000', 1.0]]
        })
        .position({ x: 0, y: '100%' })
        .markAnchor({ x: 0, y: 64 })
      }

      // Details panel
      if (this.showDetails) {
        this.DetailsPanel()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }

  @Builder
  DetailsPanel() {
    Column() {
      Blank()

      Column() {
        Text($r('app.string.properties'))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ bottom: 16 })

        if (this.getCurrentItem()) {
          this.DetailRow('Name', this.getCurrentItem()!.name)
          this.DetailRow('Path', this.getCurrentItem()!.path)
          this.DetailRow('Size', formatFileSize(this.getCurrentItem()!.size))
          this.DetailRow('Date', formatDate(this.getCurrentItem()!.modified))
        }

        Button($r('app.string.ok'))
          .width('100%')
          .margin({ top: 16 })
          .onClick(() => {
            this.showDetails = false;
          })
      }
      .width('100%')
      .padding(24)
      .backgroundColor('#FF2B2B2B')
      .borderRadius({ topLeft: 16, topRight: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#66000000')
    .onClick(() => {
      this.showDetails = false;
    })
  }

  @Builder
  DetailRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#B3FFFFFF')
        .width(80)
      Text(value)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .layoutWeight(1)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('100%')
    .margin({ bottom: 8 })
  }

  showDeleteConfirm(): void {
    AlertDialog.show({
      title: $r('app.string.delete'),
      message: $r('app.string.confirm_delete'),
      primaryButton: {
        value: $r('app.string.cancel'),
        action: () => {}
      },
      secondaryButton: {
        value: $r('app.string.delete'),
        fontColor: '#FF0000',
        action: () => {
          promptAction.showToast({ message: 'Deleted' });
          if (this.media.length <= 1) {
            router.back();
          }
        }
      }
    });
  }
}
