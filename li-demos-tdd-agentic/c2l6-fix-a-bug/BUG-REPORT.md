Bug report #216: slugify("Rust 2024 Edition") gives "rust-2024-edition", fine.
But slugify("Rust --2024") gives "rust---2024": a run of dashes. Expected "rust-2024".
