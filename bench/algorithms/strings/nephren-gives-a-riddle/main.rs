pub struct Solution;

impl Solution {
    pub fn find_letters(questions: Vec<Vec<i64>>) -> String {
        let zero = "What are you doing at the end of the world? Are you busy? Will you save us?";
        let head = "What are you doing while sending \"";
        let middle = "\"? Are you busy? Will you send \"";
        let tail = "\"?";
        let most = 1_000_000_000_000_000_000;
        let letter_at = |text: &str, at: i64| text.as_bytes()[at as usize] as char;
        let mut length = zero.len() as i64;
        let mut lengths = vec![length];
        let mut answer = String::new();

        while length < most {
            length = length * 2 + (head.len() + middle.len() + tail.len()) as i64;
            lengths.push(length);
        }

        for question in questions {
            let mut level = question[0] as usize;
            let mut at = question[1] - 1;

            if at >= lengths.get(level).copied().unwrap_or(most) {
                answer.push('.');
                continue;
            }

            let letter = loop {
                if level == 0 {
                    break letter_at(zero, at);
                }
                if at < head.len() as i64 {
                    break letter_at(head, at);
                }

                level -= 1;
                at -= head.len() as i64;

                let inner = lengths.get(level).copied().unwrap_or(most);
                if at < inner {
                    continue;
                }

                at -= inner;

                if at < middle.len() as i64 {
                    break letter_at(middle, at);
                }

                at -= middle.len() as i64;

                if at >= inner {
                    break letter_at(tail, at - inner);
                }
            };

            answer.push(letter);
        }

        answer
    }
}
