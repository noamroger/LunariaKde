.pragma library
// Where the cards go. Every thumbnail has the same height, the largest one that
// fits; the rows are then evened out so that no window is left alone at the end.

function widths(shapes, height, o) {
    return shapes.map(function (shape) {
        const s = shape > 0 ? shape : 1.6;
        // very tall and very wide windows keep a card one can read and click
        return Math.round(height * Math.min(2.1, Math.max(0.85, s))) + o.extraWidth;
    });
}

// fills rows up to "limit" pixels; returns the index of the first card of each
function rows(sizes, limit, gap) {
    const starts = [0];
    let used = 0;
    for (let i = 0; i < sizes.length; ++i) {
        const more = (used > 0 ? gap : 0) + sizes[i];
        if (used > 0 && used + more > limit) {
            starts.push(i);
            used = sizes[i];
        } else {
            used += more;
        }
    }
    return starts;
}

function plan(shapes, o) {
    const result = { cards: [], rows: [], width: 0, height: 0 };
    if (shapes.length === 0) {
        return result;
    }
    let height = o.largest, sizes, starts;
    for (;;) {
        sizes = widths(shapes, height, o);
        starts = rows(sizes, o.maxWidth, o.gap);
        const total = starts.length * (height + o.extraHeight + o.gap) - o.gap;
        if (total <= o.maxHeight || height <= o.smallest) {
            break;      // at the smallest size the list scrolls
        }
        height = Math.max(o.smallest, height - 6);
    }

    // the narrowest limit that needs no more rows gives the evenest ones
    let low = Math.max.apply(null, sizes), high = o.maxWidth;
    while (high - low > 4) {
        const middle = (low + high) / 2;
        if (rows(sizes, middle, o.gap).length > starts.length) {
            low = middle;
        } else {
            high = middle;
        }
    }
    starts = rows(sizes, high, o.gap);

    const lengths = starts.map(function (start, r) {
        const end = r + 1 < starts.length ? starts[r + 1] : sizes.length;
        return sizes.slice(start, end).reduce((a, b) => a + b, 0) + (end - start - 1) * o.gap;
    });
    result.width = Math.max.apply(null, lengths);
    let y = 0;
    for (let r = 0; r < starts.length; ++r) {
        const end = r + 1 < starts.length ? starts[r + 1] : sizes.length;
        let x = Math.round((result.width - lengths[r]) / 2);
        result.rows.push([starts[r], end]);
        for (let i = starts[r]; i < end; ++i) {
            result.cards.push({ x: x, y: y, width: sizes[i], height: height + o.extraHeight });
            x += sizes[i] + o.gap;
        }
        y += height + o.extraHeight + o.gap;
    }
    result.height = y - o.gap;
    return result;
}

// the card above (by = -1) or below (by = 1), the closest to the middle of this one
function neighbour(plan, index, by) {
    const count = plan.rows.length;
    const row = plan.rows.findIndex(r => index >= r[0] && index < r[1]);
    if (row < 0 || count < 2) {
        return index;
    }
    const to = plan.rows[(row + by + count) % count];
    const middle = i => plan.cards[i].x + plan.cards[i].width / 2;
    let best = to[0];
    for (let i = to[0]; i < to[1]; ++i) {
        if (Math.abs(middle(i) - middle(index)) < Math.abs(middle(best) - middle(index))) {
            best = i;
        }
    }
    return best;
}
