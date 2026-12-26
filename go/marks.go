package circuits

type markLetter struct {
	letter byte
	exp    int
}

// parseMark reads a number mark (4R7, 472, 4702, 4K7) as src/marks.rs parse does.
func parseMark(text string, letters []markLetter, minLen int) (float64, error) {
	const arg = "text"
	if len(text) < minLen || len(text) > 4 {
		return 0, &Error{ErrInvalid, arg, "has a wrong number of characters"}
	}
	pos, m := -1, 0
	for i := 0; i < len(text); i++ {
		c := text[i]
		if c >= '0' && c <= '9' {
			continue
		}
		found := false
		for _, l := range letters {
			if l.letter == c {
				found = true
				if pos >= 0 {
					return 0, &Error{ErrInvalid, arg, "has more than one mark letter"}
				}
				pos, m = i, l.exp
			}
		}
		if !found {
			return 0, &Error{ErrInvalid, arg, "has a character that is not a digit or a mark letter"}
		}
	}
	number := func(s string) int {
		n := 0
		for i := 0; i < len(s); i++ {
			n = n*10 + int(s[i]-'0')
		}
		return n
	}
	switch {
	case pos >= 0:
		if len(text) == 1 {
			return 0, &Error{ErrInvalid, arg, "has no digit"}
		}
		after := len(text) - pos - 1
		return scaledInt(number(text[:pos]+text[pos+1:]), m-after), nil
	case len(text) >= 3:
		return scaledInt(number(text[:len(text)-1]), int(text[len(text)-1]-'0')), nil
	}
	return scaledInt(number(text), 0), nil
}

// ResistorFromMark reads the number mark of a resistor (3 or 4 characters: "4R7", "472",
// "4702", "4K7"; letters R, K and M) and gives the value in ohm. The error has Arg "text".
func ResistorFromMark(text string) (float64, error) {
	return parseMark(text, []markLetter{{'R', 0}, {'K', 3}, {'M', 6}}, 3)
}

// CapacitorFromMark reads the number mark of a capacitor (1 to 4 characters: "4p7", "473",
// "4n7", "4u7", "R47"; letters p, R, n and u) and gives the value in farad. The mark with
// letter p is picofarad. The error has Arg "text".
func CapacitorFromMark(text string) (float64, error) {
	return parseMark(text, []markLetter{{'p', 0}, {'R', 0}, {'n', 3}, {'u', 6}}, 1)
}
