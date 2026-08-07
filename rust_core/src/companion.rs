use crate::models::CompanionConfig;

pub fn preset_companions() -> Vec<CompanionConfig> {
    vec![
        CompanionConfig {
            name: "Kantong Saku".to_string(),
            body_shape: "kantong".to_string(),
            eye_style: "berbinar".to_string(),
            accessory: "tunas".to_string(),
            color_id: "terakota".to_string(),
            texture_id: "halus".to_string(),
        },
        CompanionConfig {
            name: "Kendi Masuk".to_string(),
            body_shape: "kendi".to_string(),
            eye_style: "berbinar".to_string(),
            accessory: "embun".to_string(),
            color_id: "sage".to_string(),
            texture_id: "tanah_liat".to_string(),
        },
        CompanionConfig {
            name: "Jamur Koral".to_string(),
            body_shape: "jamur".to_string(),
            eye_style: "ceria".to_string(),
            accessory: "bunga".to_string(),
            color_id: "lembayung".to_string(),
            texture_id: "terrazzo".to_string(),
        },
        CompanionConfig {
            name: "Kapsul Kopi".to_string(),
            body_shape: "kapsul".to_string(),
            eye_style: "mengantuk".to_string(),
            accessory: "kacamata".to_string(),
            color_id: "pasir".to_string(),
            texture_id: "kanvas".to_string(),
        },
        CompanionConfig {
            name: "Lentera Senja".to_string(),
            body_shape: "lentera".to_string(),
            eye_style: "bintang".to_string(),
            accessory: "mahkota".to_string(),
            color_id: "kuning".to_string(),
            texture_id: "halus".to_string(),
        },
        CompanionConfig {
            name: "Kaktus Meja".to_string(),
            body_shape: "kaktus".to_string(),
            eye_style: "berbinar".to_string(),
            accessory: "baret".to_string(),
            color_id: "lumut".to_string(),
            texture_id: "tanah_liat".to_string(),
        },
    ]
}

pub fn randomize_companion(seed: u64, current_name: &str) -> CompanionConfig {
    let shapes = ["kantong", "kendi", "jamur", "kapsul", "lentera", "kaktus"];
    let eyes = ["kancing", "berbinar", "mengantuk", "ceria", "bintang"];
    let accessories = ["tunas", "bunga", "baret", "mahkota", "embun", "kacamata"];
    let colors = ["sage", "terakota", "kuning", "lumut", "lembayung", "pasir"];
    let textures = ["halus", "tanah_liat", "kanvas", "terrazzo"];

    let mut state = seed ^ 0x9E3779B97F4A7C15;
    let mut next = || {
        state ^= state << 13;
        state ^= state >> 7;
        state ^= state << 17;
        state
    };

    let body_shape = shapes[(next() as usize) % shapes.len()].to_string();
    let eye_style = eyes[(next() as usize) % eyes.len()].to_string();
    let accessory = accessories[(next() as usize) % accessories.len()].to_string();
    let color_id = colors[(next() as usize) % colors.len()].to_string();
    let texture_id = textures[(next() as usize) % textures.len()].to_string();

    let name = if current_name.trim().is_empty() {
        "Teman Saku".to_string()
    } else {
        current_name.to_string()
    };

    CompanionConfig {
        name,
        body_shape,
        eye_style,
        accessory,
        color_id,
        texture_id,
    }
}
