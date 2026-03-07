import { DirectoryItem } from '../models/MediaModels';

@Component
export struct DirectoryGridItem {
  @Prop item: DirectoryItem;
  @Prop showMediaCount: boolean = true;
  onItemClick: (item: DirectoryItem) => void = () => {};

  build() {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) {
        Image(this.item.thumbnail)
          .width('100%')
          .aspectRatio(1)
          .objectFit(ImageFit.Cover)
          .borderRadius(8)
          .alt($r('app.media.startIcon'))

        Column() {
          Text(this.item.name)
            .fontSize(13)
            .fontColor(Color.White)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')

          if (this.showMediaCount) {
            Text(`${this.item.mediaCount}`)
              .fontSize(11)
              .fontColor('#B3FFFFFF')
              .width('100%')
          }
        }
        .width('100%')
        .padding({ left: 8, right: 8, bottom: 6, top: 20 })
        .linearGradient({
          direction: GradientDirection.Top,
          colors: [['#CC000000', 0.0], ['#00000000', 1.0]]
        })
        .borderRadius({ bottomLeft: 8, bottomRight: 8 })
      }
      .width('100%')
    }
    .onClick(() => {
      this.onItemClick(this.item);
    })
  }
}
