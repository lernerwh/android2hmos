import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';

interface ManageFoldersParams {
  type: string;
}

@Entry
@Component
struct ManageFoldersPage {
  @State folderType: string = 'included';
  @State folders: string[] = [];
  @State title: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as ManageFoldersParams;
    if (params) {
      this.folderType = params.type || 'included';
    }

    switch (this.folderType) {
      case 'included':
        this.title = 'Included folders';
        break;
      case 'excluded':
        this.title = 'Excluded folders';
        break;
      case 'hidden':
        this.title = 'Hidden folders';
        break;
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

        Text(this.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .layoutWeight(1)
          .margin({ left: 16 })

        if (this.folderType === 'included') {
          Image($r('app.media.ic_public_add'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
            .onClick(() => {
              promptAction.showToast({ message: 'Add folder' });
            })
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FF1B1B1B')

      if (this.folders.length === 0) {
        Column() {
          Text(this.getEmptyMessage())
            .fontSize(14)
            .fontColor('#B3FFFFFF')
            .textAlign(TextAlign.Center)
            .padding(32)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 0 }) {
          ForEach(this.folders, (folder: string) => {
            ListItem() {
              Row() {
                Text(folder)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .layoutWeight(1)

                Image($r('app.media.ic_public_remove'))
                  .width(20)
                  .height(20)
                  .fillColor('#FF0000')
                  .onClick(() => {
                    this.removeFolder(folder);
                  })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 14, bottom: 14 })
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .divider({ strokeWidth: 0.5, color: '#1FFFFFFF' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF1B1B1B')
  }

  getEmptyMessage(): string {
    switch (this.folderType) {
      case 'included':
        return 'If you have some folders which contain media, but were not recognized by the app, you can add them manually here.';
      case 'excluded':
        return 'Excluding folders will make them hidden just in Simple Gallery, they will still be visible in other applications.';
      case 'hidden':
        return 'No hidden folders found.';
      default:
        return '';
    }
  }

  removeFolder(folder: string): void {
    this.folders = this.folders.filter(f => f !== folder);
  }
}
