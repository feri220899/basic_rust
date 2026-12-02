const DETIK_PER_MENIT: u32 = 60; // TODO: ganti nilainya
const MENIT_PER_JAM: u32 = 60;   // TODO: ganti nilainya
const DETIK_PER_JAM: u32 = DETIK_PER_MENIT * MENIT_PER_JAM;

fn jam_ke_detik(jam: u32) -> u32 {
    jam * DETIK_PER_JAM
}

fn main() {
    println!("2 jam = {} detik", jam_ke_detik(2));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn konstanta_benar() {
        assert_eq!(DETIK_PER_JAM, 3600);
    }

    #[test]
    fn konversi() {
        assert_eq!(jam_ke_detik(0), 0);
        assert_eq!(jam_ke_detik(2), 7200);
    }
}