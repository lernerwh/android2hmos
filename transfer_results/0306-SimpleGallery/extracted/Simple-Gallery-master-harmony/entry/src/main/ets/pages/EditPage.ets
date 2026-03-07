import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';

interface EditParams {
  path: string;
  name: string;
}

@Entry
@Component
struct EditPage {
  @State imagePath: string = '';
  @State imageName: string = '';
  @State selectedTool: string = 'crop';
  @State rotation: number = 0;
  @State flipH: boolean = false;
  @State flipV: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as EditParams;
    if (params) {
      this.imagePath = params.path || '';
      this.imageName = params.name || '';
    }
  }

  build() {
    Column() {
      // Toolbar
      Row() {
        Image($r('app.media.ic_public_cancel'))
          .width(24)
          .height(24)
          .fillColor('#FFFFFF')
          .onClick(() => {
            router.back();
          })

        Blank()

        Text($r('app.string.basic_editor'))
          .fontSize(18)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Bold)

        Blank()

        Image($r('app.media.ic_public_ok'))
          .width(24)
          .height(24)
          .fillColor('#FFE88332')
          .onClick(() => {
            promptAction.showToast({ message: 'Image saved' });
            router.back();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FF1B1B1B')

      // Image preview area
      Column() {
        Image(this.imagePath)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Contain)
          .rotate({ angle: this.rotation })
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor(Color.Black)
      .justifyContent(FlexAlign.Center)

      // Editor tool tabs
      Row() {
        this.ToolTab($r('app.string.crop'), 'crop')
        this.ToolTab($r('app.string.transform'), 'transform')
        this.ToolTab($r('app.string.draw'), 'draw')
      }
      .width('100%')
      .height(44)
      .backgroundColor('#FF2B2B2B')

      // Tool actions
      if (this.selectedTool === 'crop') {
        this.CropActions()
      } else if (this.selectedTool === 'transform') {
        this.TransformActions()
      } else {
        this.DrawActions()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF1B1B1B')
  }

  @Builder
  ToolTab(title: Resource, tool: string) {
    Column() {
      Text(title)
        .fontSize(14)
        .fontColor(this.selectedTool === tool ? '#FFE88332' : '#FFFFFF')
        .fontWeight(this.selectedTool === tool ? FontWeight.Bold : FontWeight.Normal)

      if (this.selectedTool === tool) {
        Divider()
          .width(40)
          .color('#FFE88332')
          .strokeWidth(2)
          .margin({ top: 4 })
      }
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .height('100%')
    .onClick(() => {
      this.selectedTool = tool;
    })
  }

  @Builder
  CropActions() {
    Row() {
      this.ActionButton($r('app.string.free_aspect_ratio'), () => {
        promptAction.showToast({ message: 'Free crop' });
      })
      this.ActionButton('1:1', () => {
        promptAction.showToast({ message: '1:1 aspect ratio' });
      })
      this.ActionButton('4:3', () => {
        promptAction.showToast({ message: '4:3 aspect ratio' });
      })
      this.ActionButton('16:9', () => {
        promptAction.showToast({ message: '16:9 aspect ratio' });
      })
    }
    .width('100%')
    .height(64)
    .backgroundColor('#FF2B2B2B')
    .justifyContent(FlexAlign.SpaceEvenly)
  }

  @Builder
  TransformActions() {
    Row() {
      this.ActionButton($r('app.string.rotate_left'), () => {
        this.rotation = (this.rotation - 90) % 360;
      })
      this.ActionButton($r('app.string.rotate_right'), () => {
        this.rotation = (this.rotation + 90) % 360;
      })
      this.ActionButton($r('app.string.flip_horizontally'), () => {
        this.flipH = !this.flipH;
      })
      this.ActionButton($r('app.string.flip_vertically'), () => {
        this.flipV = !this.flipV;
      })
    }
    .width('100%')
    .height(64)
    .backgroundColor('#FF2B2B2B')
    .justifyContent(FlexAlign.SpaceEvenly)
  }

  @Builder
  DrawActions() {
    Row() {
      Column() {
        Text($r('app.string.draw'))
          .fontSize(12)
          .fontColor('#FFFFFF')
        Text('Coming soon')
          .fontSize(10)
          .fontColor('#66FFFFFF')
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .height(64)
    .backgroundColor('#FF2B2B2B')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  ActionButton(label: ResourceStr, onClick: () => void) {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
    }
    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    .onClick(() => {
      onClick();
    })
  }
}
