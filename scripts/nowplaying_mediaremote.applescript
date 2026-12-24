#!/usr/bin/osascript
use framework "Foundation"

on cleanMetadata(value)
    if value is missing value then return ""
    set textValue to current application's NSString's stringWithString:(value as text)
    repeat with separator in {tab, return, linefeed}
        set textValue to textValue's stringByReplacingOccurrencesOfString:separator withString:" "
    end repeat
    return textValue as text
end cleanMetadata

set mediaBundle to current application's NSBundle's bundleWithPath:"/System/Library/PrivateFrameworks/MediaRemote.framework"
if not mediaBundle's load() then error "MediaRemote framework unavailable"
set requestClass to current application's NSClassFromString("MRNowPlayingRequest")
set currentItem to requestClass's localNowPlayingItem()
if currentItem is missing value then return ""
set metadata to currentItem's nowPlayingInfo()
set artist to my cleanMetadata(metadata's objectForKey:"kMRMediaRemoteNowPlayingInfoArtist")
set title to my cleanMetadata(metadata's objectForKey:"kMRMediaRemoteNowPlayingInfoTitle")
if artist is "" and title is "" then return ""
set playbackStatus to "Paused"
if requestClass's localIsPlaying() then set playbackStatus to "Playing"
return playbackStatus & tab & artist & tab & title
