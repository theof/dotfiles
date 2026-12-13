#!/usr/bin/env python3

from multiprocessing.dummy import Pool as ThreadPool 
from shutil import copyfile
import subprocess
import os

from pathlib import Path
from mutagen.flac import FLAC
from mutagen.id3 import ID3, TBPM, ID3NoHeaderError
from mutagen.mp4 import MP4
from mutagen import File

def get_bpm(path):
     ext = path.lower().rsplit(".", 1)[-1]
     if ext == "flac":                                                           
         audio = FLAC(path)                                                      
         return audio.tags.get("bpm", [""])[0]
                                                                                 
     elif ext == "mp3":                                                          
         tags = ID3(path)                                                    
         return str(tags.get("TBPM"))                                    
                                                                                 
     elif ext in ("m4a", "aac"):                                                 
         audio = MP4(path)                                                       
         return audio.tags.get("tmpo", [0])[0]

     elif ext == "wav":
         tags = ID3(path)
         return str(tags.get("TBPM"))


def get_title_artist(path):
    """
    Return (title, artist) for an audio file.

    Args:
        path (str | pathlib.Path): Path to the audio file.

    Returns:
        tuple[str | None, str | None]:
            (title, artist), where either value may be None if missing.

    Raises:
        ValueError: If the file is not a supported audio format.
    """
    audio = File(Path(path), easy=True)

    if audio is None:
        raise ValueError(f"Unsupported or invalid audio file: {path}")

    title = audio.get("title", [None])[0]
    artist = audio.get("artist", [None])[0]

    for illegal in '<>:"/\\|?*':
        title = title.replace(illegal, "-")
        artist = artist.replace(illegal, "-")
    return title, artist

def transcode_collection(
        src="/home/theof/dj",
        dst="/media/theof/Armel",
        force=False,
        nthreads=4,
        supported_formats=[".mp3", ".aac", ".wav", ".aiff"],
        transcode_ext=".wav"
        ):
    """
      src: collection's original path
      dst: transcoded music destination
      force: causes all the files to be transcoded again (in case it was
    previously a bad file).
    """

    def transcode_file(elem):
        (folder, f) = elem
        dst_folder = os.path.join(dst, folder)
        src_folder = os.path.join(src, folder)

        (root, ext) = os.path.splitext(f)

        source = os.path.join(src_folder, f)

        try:
            bpm = round(float(get_bpm(source)))
            if bpm >= 100:
                bpm -= 100
            title, artist = get_title_artist(source)
            target = os.path.join(dst_folder, f"{bpm}-{title}-{artist}")
        except:
            print('Failed to parse tags for ', source, " . not renaming")
            target = os.path.join(dst_folder, root)

        if ext in supported_formats:
            target += ext
            if not os.path.exists(target) or force:
                copyfile(source, target)
        else:
            target += transcode_ext
            if not os.path.exists(target) or force:
                subprocess.run(["/usr/bin/env", "ffmpeg", "-y", "-i", source, target])

    if not os.path.exists(dst):
        os.mkdir(dst)

    pool = ThreadPool(nthreads)
    for (dirpath, dirs, files) in os.walk(src):
        folder = dirpath[len(src) + 1:]
        if not os.path.exists(os.path.join(dst, folder)):
            os.mkdir(os.path.join(dst, folder))
        print(f'Converting {folder}...')
        pool.map(transcode_file, [(folder, f) for f in files])
    
    print('Done :)')

if __name__ == '__main__':
    transcode_collection()
