import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { MediumItem, formatDuration } from '../models/MediaModels';

interface VideoParams {
  path: string;
  name: string;
}

@Entry
@Component
struct VideoPlayerPage {
  @State videoPath: string = '';
  @State videoName: string = '';
  @State isPlaying: boolean = true;
  @State isFullScreen: boolean = false;
  @State currentTime: number = 0;
  @State totalTime: number = 0;
  @State sliderValue: number = 0;
  private videoController: VideoController = new VideoController();

  aboutToAppear(): void {
    const params = router.getParams() as VideoParams;
    if (params) {
      this.videoPath = params.path || '';
      this.videoName = params.name || '';
    }
  }

  build() {
    Stack() {
      // Video player
      Video({
        src: this.videoPath,
        controller: this.videoController
      })
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Contain)
        .autoPlay(true)
        .loop(false)
        .controls(false)
        .onStart(() => {
          this.isPlaying = true;
        })
        .onPause(() => {
          this.isPlaying = false;
        })
        .onFinish(() => {
          this.isPlaying = false;
        })
        .onPrepared((event) => {
          if (event) {
            this.totalTime = event.duration;
          }
        })
        .onUpdate((event) => {
          if (event) {
            this.currentTime = event.time;
            if (this.totalTime > 0) {
              this.sliderValue = (this.currentTime / this.totalTime) * 100;
            }
          }
        })
        .onClick(() => {
          this.isFullScreen = !this.isFullScreen;
        })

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

          Text(this.videoName)
            .fontSize(16)
            .fontColor(Color.White)
            .layoutWeight(1)
            .margin({ left: 16 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Image($r('app.media.ic_public_share'))
            .width(24)
            .height(24)
            .fillColor(Color.White)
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

      // Bottom controls
      if (!this.isFullScreen) {
        Column() {
          Row() {
            Text(formatDuration(Math.floor(this.currentTime)))
              .fontSize(12)
              .fontColor(Color.White)
              .width(50)

            Slider({
              value: this.sliderValue,
              min: 0,
              max: 100,
              style: SliderStyle.OutSet
            })
              .layoutWeight(1)
              .trackColor('#66FFFFFF')
              .selectedColor('#FFE88332')
              .blockColor('#FFE88332')
              .onChange((value: number) => {
                const seekTime = (value / 100) * this.totalTime;
                this.videoController.setCurrentTime(seekTime);
              })

            Text(formatDuration(Math.floor(this.totalTime)))
              .fontSize(12)
              .fontColor(Color.White)
              .width(50)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .padding({ left: 16, right: 16 })

          Row() {
            Blank().layoutWeight(1)

            Image($r('app.media.ic_public_play_last'))
              .width(32)
              .height(32)
              .fillColor(Color.White)
              .onClick(() => {
                const seekTime = Math.max(0, this.currentTime - 10);
                this.videoController.setCurrentTime(seekTime);
              })

            Image(this.isPlaying ?
              $r('app.media.ic_public_pause') :
              $r('app.media.ic_public_play'))
              .width(48)
              .height(48)
              .fillColor(Color.White)
              .margin({ left: 24, right: 24 })
              .onClick(() => {
                if (this.isPlaying) {
                  this.videoController.pause();
                } else {
                  this.videoController.start();
                }
              })

            Image($r('app.media.ic_public_play_next'))
              .width(32)
              .height(32)
              .fillColor(Color.White)
              .onClick(() => {
                const seekTime = Math.min(this.totalTime, this.currentTime + 10);
                this.videoController.setCurrentTime(seekTime);
              })

            Blank().layoutWeight(1)
          }
          .width('100%')
          .margin({ top: 8, bottom: 16 })
        }
        .width('100%')
        .linearGradient({
          direction: GradientDirection.Top,
          colors: [['#CC000000', 0.0], ['#00000000', 1.0]]
        })
        .position({ x: 0, y: '100%' })
        .markAnchor({ x: 0, y: 130 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }
}
