use shared::read_ints;

type Piece = (i64, i64);

fn halves(piece: Piece, middle: i64) -> Vec<Piece> {
    let mut parts = Vec::new();

    if piece.0 < middle {
        parts.push((piece.0, piece.1.min(middle - 1)));
    }
    if piece.1 > middle {
        parts.push((piece.0.max(middle + 1) - middle, piece.1 - middle));
    }

    parts
}

fn size_of(piece: Piece) -> i64 {
    piece.1 - piece.0 + 1
}

fn longest(first: Piece, second: Piece, level: i64) -> i64 {
    let middle = 1 << (level - 1);
    let whole = (1, 2 * middle - 1);

    if first == whole {
        return size_of(second);
    }
    if second == whole {
        return size_of(first);
    }

    let mut best = size_of((first.0.max(second.0), first.1.min(second.1))).max(0);

    if level == 1 {
        return best;
    }

    for one in halves(first, middle) {
        for other in halves(second, middle) {
            if size_of(one).min(size_of(other)) > best {
                best = best.max(longest(one, other, level - 1));
            }
        }
    }

    best
}

fn main() {
    let numbers = read_ints();
    println!("{}", longest((numbers[0], numbers[1]), (numbers[2], numbers[3]), 30));
}
