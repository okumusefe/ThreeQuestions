//
//  Quotes.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 11.04.2026.
//

import Foundation

struct DailyQuote {
    let text: String
    let author: String
}

enum QuoteProvider {

    static let all: [DailyQuote] = [
        DailyQuote(text: "The unexamined life is not worth living.", author: "Socrates"),
        DailyQuote(text: "In the middle of difficulty lies opportunity.", author: "Albert Einstein"),
        DailyQuote(text: "It does not matter how slowly you go as long as you do not stop.", author: "Confucius"),
        DailyQuote(text: "You do not rise to the level of your goals, you fall to the level of your systems.", author: "James Clear"),
        DailyQuote(text: "Almost everything will work again if you unplug it for a few minutes, including you.", author: "Anne Lamott"),
        DailyQuote(text: "The secret of getting ahead is getting started.", author: "Mark Twain"),
        DailyQuote(text: "What you do today can improve all your tomorrows.", author: "Ralph Marston"),
        DailyQuote(text: "Reflect upon your present blessings, of which every man has plenty.", author: "Charles Dickens"),
        DailyQuote(text: "We do not learn from experience. We learn from reflecting on experience.", author: "John Dewey"),
        DailyQuote(text: "Life can only be understood backwards; but it must be lived forwards.", author: "Søren Kierkegaard"),
        DailyQuote(text: "The more that you read, the more things you will know.", author: "Dr. Seuss"),
        DailyQuote(text: "You can't go back and change the beginning, but you can start where you are and change the ending.", author: "C.S. Lewis"),
        DailyQuote(text: "Small daily improvements over time lead to stunning results.", author: "Robin Sharma"),
        DailyQuote(text: "Knowing yourself is the beginning of all wisdom.", author: "Aristotle"),
        DailyQuote(text: "Be the change you wish to see in the world.", author: "Mahatma Gandhi"),
        DailyQuote(text: "Yesterday I was clever, so I wanted to change the world. Today I am wise, so I am changing myself.", author: "Rumi"),
        DailyQuote(text: "Your future self is watching you right now through your memories.", author: "Aubrey de Grey"),
        DailyQuote(text: "Courage is not the absence of fear, but the triumph over it.", author: "Nelson Mandela"),
        DailyQuote(text: "Progress, not perfection.", author: "Unknown"),
        DailyQuote(text: "A good day starts with a positive attitude and a great cup of coffee.", author: "Unknown"),
        DailyQuote(text: "The only way to do great work is to love what you do.", author: "Steve Jobs"),
        DailyQuote(text: "In three words I can sum up everything I've learned about life: it goes on.", author: "Robert Frost"),
        DailyQuote(text: "Everything you've ever wanted is on the other side of fear.", author: "George Addair"),
        DailyQuote(text: "Success is the sum of small efforts, repeated day in and day out.", author: "Robert Collier"),
        DailyQuote(text: "An unexamined life may not be worth living, but an over-examined life is no fun either.", author: "Mark Manson"),
        DailyQuote(text: "The best time to plant a tree was 20 years ago. The second best time is now.", author: "Chinese Proverb"),
        DailyQuote(text: "You must be the person you have never had the courage to be.", author: "Paulo Coelho"),
        DailyQuote(text: "Gratitude turns what we have into enough.", author: "Aesop"),
        DailyQuote(text: "Do not wait to strike till the iron is hot; but make it hot by striking.", author: "William Butler Yeats"),
        DailyQuote(text: "Happiness is not something ready made. It comes from your own actions.", author: "Dalai Lama"),
        DailyQuote(text: "Each morning we are born again. What we do today matters most.", author: "Buddha"),
        DailyQuote(text: "The mind is everything. What you think you become.", author: "Buddha"),
        DailyQuote(text: "Growth is painful. Change is painful. But nothing is as painful as staying stuck.", author: "Mandy Hale"),
        DailyQuote(text: "You don't have to be great to start, but you have to start to be great.", author: "Zig Ziglar"),
        DailyQuote(text: "The real voyage of discovery consists not in seeking new landscapes, but in having new eyes.", author: "Marcel Proust"),
        DailyQuote(text: "Discipline is choosing between what you want now and what you want most.", author: "Abraham Lincoln"),
        DailyQuote(text: "One day or day one. You decide.", author: "Unknown"),
        DailyQuote(text: "Do something today that your future self will thank you for.", author: "Sean Patrick Flanery"),
        DailyQuote(text: "Don't count the days, make the days count.", author: "Muhammad Ali"),
        DailyQuote(text: "It's not about how much we give, but how much love we put into giving.", author: "Mother Teresa"),
    ]

    static var today: DailyQuote {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return all[(dayOfYear - 1) % all.count]
    }
}
