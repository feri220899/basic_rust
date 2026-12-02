fn sapa(nama: &str) -> String {
    format!("Halo, {}!", nama)
}

fn main() {
    println!("{}", sapa("Feri"));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sapa_benar() {
        assert_eq!(sapa("Feri"), "Halo, Feri!");
        assert_eq!(sapa("Rust"), "Halo, Rust!");
    }
}
