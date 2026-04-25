import wave
import math
import struct

sample_rate = 44100
duration = 0.15
freq = 300.0 # A nice bouncy plonk sound

with wave.open('/home/mrnonchalant/Documents/game tennis/tennis_game_client/assets/audio/bounce.wav', 'w') as f:
    f.setnchannels(1)
    f.setsampwidth(2)
    f.setframerate(sample_rate)
    for i in range(int(sample_rate * duration)):
        # Frequency drop for a plop sound
        current_freq = freq * math.exp(-i / (sample_rate * duration * 0.5))
        value = int(32767.0 * math.cos(2.0 * math.pi * current_freq * i / sample_rate) * math.exp(-i / (sample_rate * duration * 0.2)))
        data = struct.pack('<h', value)
        f.writeframesraw(data)
