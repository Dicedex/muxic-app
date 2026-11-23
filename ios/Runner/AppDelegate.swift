import Flutter
import MediaPlayer
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var mediaChannel: FlutterMethodChannel?
  private var remoteCommandsConfigured = false
  private var currentArtworkUrl: String = ""
  private var cachedArtwork: MPMediaItemArtwork?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    let channel = FlutterMethodChannel(
      name: "com.example.muxic_app/media_notification",
      binaryMessenger: messenger
    )
    mediaChannel = channel

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      switch call.method {
      case "updateMediaState":
        if let args = call.arguments as? [String: Any] {
          self.configureRemoteCommandsIfNeeded()
          self.updateNowPlaying(args: args)
        }
        result(nil)
      case "clearMediaState":
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func configureRemoteCommandsIfNeeded() {
    if remoteCommandsConfigured { return }
    remoteCommandsConfigured = true

    let center = MPRemoteCommandCenter.shared()
    center.playCommand.isEnabled = true
    center.playCommand.addTarget { [weak self] _ in
      self?.mediaChannel?.invokeMethod("play", arguments: nil)
      return .success
    }

    center.pauseCommand.isEnabled = true
    center.pauseCommand.addTarget { [weak self] _ in
      self?.mediaChannel?.invokeMethod("pause", arguments: nil)
      return .success
    }

    center.togglePlayPauseCommand.isEnabled = true
    center.togglePlayPauseCommand.addTarget { [weak self] _ in
      self?.mediaChannel?.invokeMethod("togglePlayPause", arguments: nil)
      return .success
    }

    center.nextTrackCommand.isEnabled = true
    center.nextTrackCommand.addTarget { [weak self] _ in
      self?.mediaChannel?.invokeMethod("next", arguments: nil)
      return .success
    }

    center.previousTrackCommand.isEnabled = true
    center.previousTrackCommand.addTarget { [weak self] _ in
      self?.mediaChannel?.invokeMethod("previous", arguments: nil)
      return .success
    }

    center.changePlaybackPositionCommand.isEnabled = true
    center.changePlaybackPositionCommand.addTarget { [weak self] event in
      guard let posEvent = event as? MPChangePlaybackPositionCommandEvent else {
        return .commandFailed
      }
      self?.mediaChannel?.invokeMethod(
        "seekTo",
        arguments: ["positionMs": Int(posEvent.positionTime * 1000.0)]
      )
      return .success
    }
  }

  private func updateNowPlaying(args: [String: Any]) {
    let title = (args["title"] as? String) ?? "Dunda"
    let artist = (args["artist"] as? String) ?? ""
    let album = (args["album"] as? String) ?? "Dunda"
    let artworkUrl = (args["artworkUrl"] as? String) ?? ""
    let isPlaying = (args["isPlaying"] as? Bool) ?? false
    let isLive = (args["isLive"] as? Bool) ?? false
    let durationSec = ((args["durationMs"] as? NSNumber)?.doubleValue ?? 0.0) / 1000.0
    let positionSec = ((args["positionMs"] as? NSNumber)?.doubleValue ?? 0.0) / 1000.0
    let rate = (args["playbackRate"] as? NSNumber)?.doubleValue ?? 1.0

    var info: [String: Any] = [
      MPMediaItemPropertyTitle: title,
      MPMediaItemPropertyArtist: artist,
      MPMediaItemPropertyAlbumTitle: album,
      MPNowPlayingInfoPropertyIsLiveStream: isLive,
      MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? rate : 0.0,
    ]
    if !isLive && durationSec > 0.0 {
      info[MPMediaItemPropertyPlaybackDuration] = durationSec
      info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = positionSec
    }
    if artworkUrl != currentArtworkUrl {
      currentArtworkUrl = artworkUrl
      cachedArtwork = nil
      loadArtworkAsync(urlString: artworkUrl)
    }
    if let art = cachedArtwork {
      info[MPMediaItemPropertyArtwork] = art
    }
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
  }

  private func loadArtworkAsync(urlString: String) {
    guard let url = URL(string: urlString), urlString.hasPrefix("http") else { return }
    URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
      guard let self = self,
            let data = data,
            let image = UIImage(data: data),
            self.currentArtworkUrl == urlString else { return }
      let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
      DispatchQueue.main.async {
        self.cachedArtwork = artwork
        if var existing = MPNowPlayingInfoCenter.default().nowPlayingInfo {
          existing[MPMediaItemPropertyArtwork] = artwork
          MPNowPlayingInfoCenter.default().nowPlayingInfo = existing
        }
      }
    }.resume()
  }
}
