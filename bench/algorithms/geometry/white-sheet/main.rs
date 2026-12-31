use shared::read_ints;

type Sheet = [i64; 4];

fn read_sheet() -> Sheet {
    let ends = read_ints();
    [ends[0], ends[1], ends[2], ends[3]]
}

fn common(one: Sheet, other: Sheet) -> Sheet {
    [one[0].max(other[0]), one[1].max(other[1]), one[2].min(other[2]), one[3].min(other[3])]
}

fn area(sheet: Sheet) -> i64 {
    (sheet[2] - sheet[0]).max(0) * (sheet[3] - sheet[1]).max(0)
}

fn main() {
    let white = read_sheet();
    let first = common(white, read_sheet());
    let second = common(white, read_sheet());
    let hidden = area(first) + area(second) - area(common(first, second));
    println!("{}", if area(white) > hidden { "YES" } else { "NO" });
}
