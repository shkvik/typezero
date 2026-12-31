use shared::read_int;

fn main() {
    let squares = read_int();
    let mut tables = Vec::new();

    for rows in 1.. {
        let own = rows * (rows + 1) * (2 * rows + 1) / 6;

        if own > squares {
            break;
        }

        let step = rows * (rows + 1) / 2;

        if (squares - own) % step == 0 {
            tables.push((rows, rows + (squares - own) / step));
        }
    }

    let mirrored: Vec<(i64, i64)> = tables
        .iter()
        .rev()
        .filter(|(rows, columns)| rows != columns)
        .map(|(rows, columns)| (*columns, *rows))
        .collect();
    tables.extend(mirrored);
    println!("{}", tables.len());

    for (rows, columns) in tables {
        println!("{rows} {columns}");
    }
}
