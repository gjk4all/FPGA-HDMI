#!/usr/bin/python
from PIL import Image, ImageDraw, ImageFont

# --- Configuration ---
TTF_PATH = "ModernDOS8x16.ttf"  # Path to your .ttf file
OUTPUT_MEM = "build/font_8x16.mem"    # Output Verilog .mem file
FONT_SIZE = 16                  # Adjust (12-16) to best fit the 8x16 cell
Y_OFFSET = 0                    # Vertical nudge (can be negative or positive)
ENCODING = "cp437"              # Use "cp437" for extended DOS/VGA chars, or "latin-1"

def generate_mem():
    font = ImageFont.truetype(TTF_PATH, FONT_SIZE)

    with open(OUTPUT_MEM, "w") as f:
        for code in range(256):
            # Create a 1-bit monochrome 8x16 canvas (0 = black, 1 = white)
            img = Image.new("1", (8, 16), 0)
            draw = ImageDraw.Draw(img)

            # Decode byte value into a character
            try:
                char = bytes([code]).decode(ENCODING)
            except UnicodeDecodeError:
                char = " "

            # Draw printable characters onto the cell
            if code >= 32:
                draw.text((0, Y_OFFSET), char, font=font, fill=1)

            # Convert each of the 16 rows into an 8-bit hex value
            for y in range(16):
                row_byte = 0
                for x in range(8):
                    if img.getpixel((x, y)):
                        # Set bit (MSB = x=0, LSB = x=7)
                        row_byte |= (1 << (7 - x))
                f.write(f"{row_byte:02X}\n")

    print(f"Done! Generated {OUTPUT_MEM} (4096 bytes).")

if __name__ == "__main__":
    generate_mem()

