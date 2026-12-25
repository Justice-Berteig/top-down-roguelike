pub const Texture = enum{
    cursor,
    lil_guy,
    missing_texture
};


pub fn pathForTexture(texture: Texture) [:0]const u8 {
    switch(texture) {
        Texture.cursor  => return "resources/cursor.png",
        Texture.lil_guy => return "resources/lil_guy.png",
        else            => return "resources/missing_texture.png",
    }
}
