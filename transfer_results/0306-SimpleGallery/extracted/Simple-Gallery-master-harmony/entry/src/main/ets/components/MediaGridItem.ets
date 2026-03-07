import { MediumItem, TYPE_VIDEOS, TYPE_GIFS, formatDuration } from '../models/MediaModels';

@Component
export struct MediaGridItem {
  @Prop item: MediumItem;
  @Prop showVideoDuration: boolean = true;
  @Prop isSelected: boolean = false;
  onItemClick: (item: MediumItem) => void = () => {};
  onItemLongPress: (item: MediumItem) => void = () => {};

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Image(this.item.path)
        .width('100%')
        .aspectRatio(1)
        .objectFit(ImageFit.Cover)
        .borderRadius(2)
        .alt($r('app.media.startIcon'))

      if (this.item.type === TYPE_VIDEOS && this.showVideoDuration) {
        Text(formatDuration(this.item.videoDuration))
          .fontSize(11)
          .fontColor(Color.White)
          .padding({ left: 4, right: 4, top: 2, bottom: 2 })
          .backgroundColor('#66000000')
          .borderRadius(4)
          .margin({ right: 4, top: 4 })
      }

      if (this.item.type === TYPE_GIFS) {
        Text('GIF')
          .fontSize(10)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .padding({ left: 4, right: 4, top: 2, bottom: 2 })
          .backgroundColor('#66000000')
          .borderRadius(4)
          .margin({ right: 4, top: 4 })
      }

      if (this.item.isFavorite) {
        Image($r('app.media.ic_public_favor_filled'))
          .width(16)
          .height(16)
          .fillColor('#FFE88332')
          .margin({ left: 4, bottom: 4 })
          .position({ x: 4, y: '100%' })
          .markAnchor({ x: 0, y: 20 })
      }

      if (this.isSelected) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#33E88332')
          .borderRadius(2)

        Image($r('app.media.ic_public_select_all'))
          .width(22)
          .height(22)
          .fillColor('#FFE88332')
          .margin(4)
      }
    }
    .width('100%')
    .onClick(() => {
      this.onItemClick(this.item);
    })
    .gesture(
      LongPressGesture()
        .onAction(() => {
          this.onItemLongPress(this.item);
        })
    )
  }
}
