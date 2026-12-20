use std::{env, fs, io};

fn main() -> io::Result<()> {
    let current_dir = env::current_dir()?;
    println!("--- Listing contents of: {} ---", current_dir.display());
    let mut filenames = fs::read_dir(&current_dir)?
        .map(|entry| entry.map(|entry| entry.file_name()))
        .collect::<io::Result<Vec<_>>>()?;

    filenames.sort();

    for name in filenames {
        println!("{}", name.to_string_lossy());
    }

    println!("------------------------------------");
    Ok(())
}