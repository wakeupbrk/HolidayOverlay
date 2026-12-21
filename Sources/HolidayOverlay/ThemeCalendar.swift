import Foundation

/// Works out which theme is active on a given day.
///
/// Each holiday contributes one or more date windows. When windows overlap, the shortest one wins
/// (so a one-week holiday shows inside a month-long one, and short "core day" windows such as
/// Halloween night always win). Days with no holiday fall back to the season.
enum ThemeCalendar {
    struct Window {
        let id: ThemeID
        let start: Date   // start of day, inclusive
        let end: Date     // start of day, inclusive
        var days: Int { Int((end.timeIntervalSince(start) / 86400).rounded()) + 1 }
    }

    private static var greg: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = .current; return c }
    private static var cache: [Int: [Window]] = [:]

    /// The theme for `date`, given which opt-in holidays the user has turned on.
    static func theme(on date: Date, optIns: Set<ThemeID>) -> ThemeID {
        let day = greg.startOfDay(for: date)
        let y = greg.component(.year, from: day)
        let hits = (windows(year: y - 1) + windows(year: y))
            .filter { (!$0.id.optIn || optIns.contains($0.id)) && $0.start <= day && day <= $0.end }
        if let best = hits.min(by: { $0.days < $1.days }) { return best.id }
        return season(of: day)
    }

    /// The next change of theme after `date` (within ~6 months), for the menu.
    static func next(after date: Date, optIns: Set<ThemeID>) -> (id: ThemeID, date: Date)? {
        let current = theme(on: date, optIns: optIns)
        var d = greg.startOfDay(for: date)
        for _ in 0..<190 {
            d = greg.date(byAdding: .day, value: 1, to: d)!
            let t = theme(on: d, optIns: optIns)
            if t != current { return (t, d) }
        }
        return nil
    }

    static func season(of date: Date) -> ThemeID {
        switch greg.component(.month, from: date) {
        case 3...5: return .spring
        case 6...8: return .summer
        case 9...11: return .autumn
        default: return .winter
        }
    }

    // MARK: Windows for one Gregorian year

    static func windows(year y: Int) -> [Window] {
        if let w = cache[y] { return w }
        var w: [Window] = []
        func add(_ id: ThemeID, _ s: Date, _ e: Date) { w.append(Window(id: id, start: s, end: e)) }
        func add(_ id: ThemeID, around d: Date, _ before: Int, _ after: Int) {
            add(id, shift(d, -before), shift(d, after))
        }

        add(.newYear, date(y, 12, 28), date(y + 1, 1, 4))

        if let lny = find(y, from: (1, 15), days: 45, cal: .chinese, month: 1, day: 1) {
            add(.lunarNewYear, around: lny, 7, 14)       // a week before → Lantern Festival
            add(.lunarNewYear, around: lny, 1, 1)        // the days themselves always win
        }
        add(.valentines, date(y, 2, 7), date(y, 2, 14))
        add(.stPatricks, date(y, 3, 10), date(y, 3, 17))
        add(.stPatricks, date(y, 3, 17), date(y, 3, 17))
        if let h = holi[y] { add(.holi, around: date(y, h.0, h.1), 5, 1) }
        let e = easter(y)
        add(.easter, around: e, 14, 1)
        add(.easter, around: e, 2, 1)                    // Good Friday → Easter Monday
        add(.nowruz, date(y, 3, 16), date(y, 4, 2))
        add(.songkran, date(y, 4, 10), date(y, 4, 16))

        // Islamic dates (Umm al-Qura; local moon sighting may differ by a day). Opt-in.
        for r in findAll(y, cal: .islamicUmmAlQura, month: 9, day: 1) { add(.ramadanEid, r, shift(r, 28)) }
        for eid in findAll(y, cal: .islamicUmmAlQura, month: 10, day: 1) { add(.ramadanEid, eid, shift(eid, 2)) }
        for adha in findAll(y, cal: .islamicUmmAlQura, month: 12, day: 10) { add(.ramadanEid, around: adha, 1, 3) }

        if let m = find(y, from: (8, 28), days: 45, cal: .chinese, month: 8, day: 15) { add(.midAutumn, around: m, 5, 2) }
        add(.halloween, date(y, 10, 17), date(y, 10, 31))
        add(.halloween, date(y, 10, 30), date(y, 10, 31))
        if let d = diwali[y] { add(.diwali, around: date(y, d.0, d.1), 6, 1) }
        add(.diaDeMuertos, date(y, 10, 28), date(y, 11, 2))
        add(.thanksgiving, around: thanksgiving(y), 7, 3)
        add(.christmas, date(y, 12, 1), date(y, 12, 27))
        add(.christmas, date(y, 12, 24), date(y, 12, 25))
        if let k = find(y, from: (11, 20), days: 45, cal: .hebrew, month: 3, day: 25) {
            add(.hanukkah, around: k, 1, 7)              // 8 nights, from the evening before
        }
        cache[y] = w
        return w
    }

    // MARK: Date rules

    /// Holi (the day of colours). Hindu lunisolar, so a table; checked against moon phases.
    static let holi: [Int: (Int, Int)] = [
        2025: (3, 14), 2026: (3, 4), 2027: (3, 22), 2028: (3, 11), 2029: (3, 1), 2030: (3, 20),
        2031: (3, 10), 2032: (3, 27), 2033: (3, 16), 2034: (3, 5), 2035: (3, 24), 2036: (3, 12),
    ]
    /// Diwali (Lakshmi Puja day). Hindu lunisolar, so a table; checked against moon phases.
    static let diwali: [Int: (Int, Int)] = [
        2025: (10, 21), 2026: (11, 8), 2027: (10, 29), 2028: (10, 17), 2029: (11, 5), 2030: (10, 26),
        2031: (11, 14), 2032: (11, 2), 2033: (10, 22), 2034: (11, 10), 2035: (10, 30), 2036: (10, 19),
    ]

    /// Western Easter Sunday (anonymous Gregorian computus).
    static func easter(_ y: Int) -> Date {
        let a = y % 19, b = y / 100, c = y % 100, d = b / 4, e = b % 4
        let f = (b + 8) / 25, g = (b - f + 1) / 3, h = (19 * a + b - d - g + 15) % 30
        let i = c / 4, k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31, day = (h + l - 7 * m + 114) % 31 + 1
        return date(y, month, day)
    }

    /// US Thanksgiving: fourth Thursday of November.
    static func thanksgiving(_ y: Int) -> Date {
        let nov1 = date(y, 11, 1)
        let wd = greg.component(.weekday, from: nov1)          // 1 = Sunday … 5 = Thursday
        return shift(nov1, (5 - wd + 7) % 7 + 21)
    }

    static func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        greg.date(from: DateComponents(year: y, month: m, day: d))!
    }
    private static func shift(_ d: Date, _ days: Int) -> Date { greg.date(byAdding: .day, value: days, to: d)! }

    /// First day from (month, day) of year `y` on which another calendar shows month/day.
    private static func find(_ y: Int, from start: (Int, Int), days: Int, cal id: Calendar.Identifier,
                             month: Int, day: Int) -> Date? {
        let cal = Calendar(identifier: id)
        var d = date(y, start.0, start.1)
        for _ in 0..<days {
            let c = cal.dateComponents([.month, .day], from: d)
            if c.month == month && c.day == day && c.isLeapMonth != true { return d }
            d = shift(d, 1)
        }
        return nil
    }

    /// Every day of Gregorian year `y` on which another calendar shows month/day.
    private static func findAll(_ y: Int, cal id: Calendar.Identifier, month: Int, day: Int) -> [Date] {
        let cal = Calendar(identifier: id)
        var out: [Date] = []
        var d = date(y, 1, 1)
        while greg.component(.year, from: d) == y {
            let c = cal.dateComponents([.month, .day], from: d)
            if c.month == month && c.day == day { out.append(d) }
            d = shift(d, 1)
        }
        return out
    }
}
