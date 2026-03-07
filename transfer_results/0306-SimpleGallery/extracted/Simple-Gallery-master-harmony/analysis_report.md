# Android Analysis Report: Simple Gallery Pro

## 1. Project Structure
```
Simple-Gallery-master/
├── app/
│   ├── src/main/
│   │   ├── kotlin/com/simplemobiletools/gallery/pro/
│   │   │   ├── activities/    (18 activities + SimpleActivity base)
│   │   │   ├── adapters/      (8 adapters)
│   │   │   ├── asynctasks/    (1 async task - GetMediaAsynctask)
│   │   │   ├── databases/     (1 - GalleryDatabase with Room)
│   │   │   ├── dialogs/       (20 dialog classes)
│   │   │   ├── extensions/    (7 Kotlin extension files)
│   │   │   ├── fragments/     (3 - PhotoFragment, VideoFragment, ViewPagerFragment)
│   │   │   ├── helpers/       (13 helper classes)
│   │   │   ├── interfaces/    (7 - 5 DAOs + 2 listeners)
│   │   │   ├── jobs/          (1 - NewPhotoFetcher JobService)
│   │   │   ├── models/        (9 data models)
│   │   │   ├── receivers/     (2 broadcast receivers)
│   │   │   ├── svg/           (4 SVG/Glide integration)
│   │   │   └── views/         (3 custom views)
│   │   ├── res/
│   │   │   ├── drawable/      (25 vector & shape drawables)
│   │   │   ├── layout/        (43 XML layouts)
│   │   │   ├── menu/          (13 menu XMLs)
│   │   │   ├── mipmap-*/      (99 icon files across densities)
│   │   │   ├── values/        (strings, colors, dimens, styles, bools, integers)
│   │   │   └── values-*/      (40+ locale directories)
│   │   └── AndroidManifest.xml
│   └── build.gradle.kts
├── settings.gradle.kts
└── gradle/libs.versions.toml
```

- **Build system**: Gradle with Kotlin DSL, version catalog (libs.versions.toml)
- **App ID**: com.simplemobiletools.gallery.pro
- **Version**: 6.28.1 (code 396)
- **SDK**: minSdk 23, targetSdk 33, compileSdk 34

## 2. Functional Decomposition

### Core Functions
| Function | Components | Description |
|----------|-----------|-------------|
| Gallery browsing | MainActivity, DirectoryAdapter | Browse folders/albums as grid or list |
| Media viewing | MediaActivity, MediaAdapter | View photos/videos in a folder |
| Fullscreen viewer | ViewPagerActivity, PhotoFragment, VideoFragment | Swipe through media fullscreen |
| Video playback | VideoPlayerActivity | Dedicated video player with ExoPlayer |
| Search | SearchActivity | Search media files across all folders |

### Supporting Functions
| Function | Components | Description |
|----------|-----------|-------------|
| Image editing | EditActivity, EditorDrawCanvas | Crop, rotate, flip, draw, filters |
| Slideshow | ViewPagerActivity (slideshow mode) | Auto-advancing photo slideshow |
| Set wallpaper | SetWallpaperActivity | Set image as home/lock screen wallpaper |
| Favorites | FavoritesDao, Medium.isFavorite | Mark/unmark media as favorites |
| Recycle bin | MediaActivity (RECYCLE_BIN path) | Soft delete with 30-day cleanup |
| Folder management | IncludedFoldersActivity, ExcludedFoldersActivity, HiddenFoldersActivity | Include/exclude/hide folders |
| Sort & group | ChangeSortingDialog, ChangeGroupingDialog | Multiple sort/group criteria |
| Filter media | FilterMediaDialog | Filter by type (images, videos, GIFs, etc.) |
| Settings | SettingsActivity | 50+ configurable preferences |
| Widget | WidgetConfigureActivity, MyWidgetProvider | Home screen folder widget |
| Panorama | PanoramaPhotoActivity, PanoramaVideoActivity | 360-degree photo/video viewer |

### Infrastructure Functions
| Function | Components | Description |
|----------|-----------|-------------|
| Room database | GalleryDatabase (5 tables) | media, directories, widgets, date_takens, favorites |
| Media fetching | MediaFetcher, GetMediaAsynctask | Query MediaStore for media files |
| Configuration | Config (SharedPreferences wrapper) | 50+ settings keys |
| Image loading | Glide, Picasso, SVG module | Load and cache images |
| Video playback | ExoPlayer (Media3) | Hardware-accelerated video |
| File operations | Activity extensions | Copy, move, delete, rename |
| Background fetch | NewPhotoFetcher (JobService) | Monitor for new photos |
| Boot receiver | BootCompletedReceiver | Schedule photo fetcher on boot |

## 3. UI Inventory

### Pages (18 Activities + 3 Fragments)
1. **SplashActivity** — App launcher/splash screen
2. **MainActivity** — Directory grid (folder albums)
3. **MediaActivity** — Media grid within a folder
4. **ViewPagerActivity** — Fullscreen photo swiper
5. **SearchActivity** — Media search
6. **SettingsActivity** — Settings (50+ options)
7. **EditActivity** — Image editor
8. **PhotoActivity** — External VIEW intent handler for images
9. **VideoActivity** — External VIEW intent handler for videos
10. **VideoPlayerActivity** — Dedicated video player
11. **PhotoVideoActivity** — Combined photo/video external viewer
12. **SetWallpaperActivity** — Wallpaper setter
13. **PanoramaPhotoActivity** — 360 photo viewer (Google VR)
14. **PanoramaVideoActivity** — 360 video viewer (Google VR)
15. **IncludedFoldersActivity** — Manage included folders
16. **ExcludedFoldersActivity** — Manage excluded folders
17. **HiddenFoldersActivity** — Manage hidden folders
18. **WidgetConfigureActivity** — Widget setup
19. **PhotoFragment** — Photo display with zoom/gestures
20. **VideoFragment** — Video playback fragment
21. **ViewPagerFragment** — Base fragment for viewer

### Custom Components
- **EditorDrawCanvas** — Canvas for drawing on images
- **InstantItemSwitch** — Quick prev/next tap areas
- **MediaSideScroll** — Brightness/volume gesture control

### Resource Summary
| Resource Type      | Count  | Notes                                    |
|-------------------|--------|------------------------------------------|
| Layout XML        | 43     | ConstraintLayout, RelativeLayout, etc.   |
| Drawable (vector) | 23     | Icons for editor, navigation             |
| Drawable (shape)  | 2      | Background shapes                        |
| Mipmap            | 99     | 19 color variants across 5+ densities    |
| String entries    | ~300   | Including ~100 PESDK editor strings      |
| Color entries     | 2      | crop_image_view_bg, circle_black_bg      |
| Dimen entries     | 29     | UI dimensions                            |
| Style entries     | ~5     | AppTheme, SplashTheme, etc.              |
| Menu XML          | 13     | Options and contextual action menus      |
| Locales           | 40+    | ar, az, be, bg, bn, ca, cs, da, de, el, eo, es, et, eu, fa, fi, fr, gl, hr, hu, in, it, iw, ja, ko, lt, nb, ne, nl, pa, pl, pt, pt-BR, ro, ru, sk, sl, sr, sv, ta, tr, uk, vi, zh-CN, zh-HK, zh-TW |

## 4. Navigation Flow
```
SplashActivity → MainActivity (folder grid/list)
    ├── MediaActivity (media thumbnails in folder)
    │     ├── ViewPagerActivity (fullscreen swipe viewer)
    │     │     ├── PhotoFragment (image with zoom)
    │     │     ├── VideoFragment (inline video)
    │     │     └── Slideshow mode
    │     └── VideoPlayerActivity (dedicated player)
    ├── SearchActivity (search across folders)
    ├── SettingsActivity
    │     ├── IncludedFoldersActivity
    │     ├── ExcludedFoldersActivity
    │     └── HiddenFoldersActivity
    ├── EditActivity (image editor)
    └── SetWallpaperActivity
```

## 5. Data Layer

### Database Schema (Room - gallery.db v10)
- **media**: id, filename, full_path (unique), parent_path, last_modified, date_taken, size, type, video_duration, is_favorite, deleted_ts, media_store_id
- **directories**: id, path (unique), thumbnail, filename, media_count, last_modified, date_taken, size, location, media_types, sort_value
- **widgets**: id, widget_id (unique), folder_path
- **date_takens**: id, full_path (unique), filename, parent_path, date_taken, last_fixed, last_modified
- **favorites**: id, full_path (unique), filename, parent_path

### No Network Layer
Pure offline gallery app. No API calls, no network dependencies.

## 6. Permissions
| Permission               | Purpose                | Runtime? |
|--------------------------|------------------------|----------|
| WRITE_EXTERNAL_STORAGE   | File operations        | Yes      |
| READ_MEDIA_IMAGES        | Read images (API 33+)  | Yes      |
| READ_MEDIA_VIDEO         | Read videos (API 33+)  | Yes      |
| SET_WALLPAPER            | Wallpaper setting      | No       |
| RECEIVE_BOOT_COMPLETED   | Boot receiver          | No       |
| ACCESS_MEDIA_LOCATION    | EXIF GPS data          | Yes      |
| POST_NOTIFICATIONS       | Notifications (API 33+)| Yes      |
| MANAGE_EXTERNAL_STORAGE  | All files access       | Special  |

## 7. Third-party Libraries
| Library                     | Version | Purpose              |
|-----------------------------|---------|----------------------|
| Simple-Commons              | 9e60e24 | UI framework/utils   |
| Room                        | 2.6.0b  | SQLite ORM           |
| Glide                       | 4.16.0  | Image loading        |
| Picasso                     | 2.71828 | Image loading        |
| ExoPlayer (Media3)          | 1.1.0   | Video playback       |
| android-image-cropper       | 4.5.0   | Image crop widget    |
| android-gif-drawable        | 1.2.25  | GIF rendering        |
| gestureviews                | custom  | Gesture handling     |
| subsamplingscaleimageview   | custom  | Deep zoom images     |
| androidsvg-aar              | 1.4     | SVG rendering        |
| Google VR SDK (pano+video)  | 1.180.0 | 360 panorama         |
| sanselan                    | 0.97    | Image EXIF parsing   |
| OkHttp                      | 4.9.0   | HTTP client (unused) |
| OkIO                        | 3.0.0   | I/O utilities        |
| awebp + apng                | 2.28.0  | Animated image format|
| imagefilters                | 1.0.7   | Image filters        |
