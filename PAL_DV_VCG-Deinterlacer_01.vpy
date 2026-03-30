import vapoursynth as vs
import havsfunc as haf

core = vs.core

# Input file
input_file = r'D:/VCG/PAL_DV.avi'

# Load source
# Try lsmas (L-SMASH Works) first
try:
    clip = core.lsmas.LWLibavSource(r'D:/VCG/PAL_DV.avi', stream_index=0, cache=0, fpsnum=25, fpsden=1)
except AttributeError:
    # Fall back to ffms2
    clip = core.ffms2.Source(r'D:/VCG/PAL_DV.avi')

# Deinterlace with QTGMC
# PAL DV (MiniDV) is Bottom Field First (BFF) - TFF=False
clip = haf.QTGMC(clip, Preset="Slow", TFF=False)

clip.set_output()
