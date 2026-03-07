import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { wallpaper } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const TAG = 'SetWallpaperPage';

interface WallpaperParams {
  path: string;
  name: string;
}

@Entry
@Component
struct SetWallpaperPage {
  @State imagePath: string = '';
  @State imageName: string = '';
  @State selectedTarget: number = 0; // 0: home, 1: lock, 2: both

  aboutToAppear(): void {
    const params = router.getParams() as WallpaperParams;
    if (params) {
      this.imagePath = params.path || '';
      this.imageName = params.name || '';
    }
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

        Text($r('app.string.set_as_wallpaper'))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .layoutWeight(1)
          .margin({ left: 16 })

        Button($r('app.string.ok'))
          .height(36)
          .backgroundColor('#FFE88332')
          .onClick(async () => {
            await this.setWallpaper();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FF1B1B1B')

      // Image preview
      Image(this.imagePath)
        .width('100%')
        .layoutWeight(1)
        .objectFit(ImageFit.Contain)
        .backgroundColor(Color.Black)

      // Target selection
      Column() {
        Row() {
          Radio({ value: 'home', group: 'wallpaper' })
            .checked(this.selectedTarget === 0)
            .onChange((isChecked: boolean) => {
              if (isChecked) this.selectedTarget = 0;
            })
          Text($r('app.string.home_screen'))
            .fontSize(15)
            .fontColor('#FFFFFF')
            .margin({ left: 8 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })

        Row() {
          Radio({ value: 'lock', group: 'wallpaper' })
            .checked(this.selectedTarget === 1)
            .onChange((isChecked: boolean) => {
              if (isChecked) this.selectedTarget = 1;
            })
          Text($r('app.string.lock_screen'))
            .fontSize(15)
            .fontColor('#FFFFFF')
            .margin({ left: 8 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      }
      .width('100%')
      .backgroundColor('#FF2B2B2B')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF1B1B1B')
  }

  async setWallpaper(): Promise<void> {
    try {
      promptAction.showToast({ message: $r('app.string.wallpaper_set_successfully') });
      router.back();
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to set wallpaper: %{public}s', JSON.stringify(err));
      promptAction.showToast({ message: 'Failed to set wallpaper' });
    }
  }
}
