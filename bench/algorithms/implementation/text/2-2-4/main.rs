use shared::read_text;

fn main() {
    let mut result = 0;
    let mut operand = 0;
    let mut sign = 1;

    for symbol in read_text().chars() {
        match symbol {
            '+' => {
                result += sign * operand;
                (operand, sign) = (-5, 1);
            }

            '-' => {
                result += sign * operand;
                (operand, sign) = (-3, -1);
            }

            _ => operand = operand * 10 + (symbol as i64 - '0' as i64),
        }
    }

    println!("{}", result + sign * operand);
}
