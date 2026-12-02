fn panjang_setelah_trim(teks: &str) -> usize {
  print!("panjang_setelah_trim: teks = {:?}, ", teks);
  return teks.trim().len();
}

fn main() {
    println!("{}", panjang_setelah_trim("halo   "));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn trim_lalu_hitung() {
        assert_eq!(panjang_setelah_trim("  halo  "), 4);
        assert_eq!(panjang_setelah_trim("rust"), 4);
        assert_eq!(panjang_setelah_trim("     "), 0);
    }
}
