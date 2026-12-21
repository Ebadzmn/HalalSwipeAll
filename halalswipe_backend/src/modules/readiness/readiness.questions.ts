export type ReadinessCategory = 'deen' | 'finance' | 'emotional' | 'family' | 'vision';

export interface ReadinessQuestion {
  id: string;
  category: ReadinessCategory;
  text: string;
  /** options are ordered; `score` (0-3) is never sent to the client */
  options: { text: string; score: number }[];
}

export const CATEGORY_LABELS: Record<ReadinessCategory, string> = {
  deen: 'Deen & Spiritual Life',
  finance: 'Financial Readiness',
  emotional: 'Emotional Maturity',
  family: 'Family & Wali',
  vision: 'Life Vision',
};

export const CATEGORY_ADVICE: Record<ReadinessCategory, string> = {
  deen: 'Strengthen your daily Salah and Quran routine first. A shared spiritual foundation brings barakah to a marriage.',
  finance: 'Build a simple budget and savings plan, and learn about Mahr and the husband\'s maintenance (nafaqah) responsibilities.',
  emotional: 'Practise calm communication and patience. Consider talking to a trusted elder or counsellor about handling conflict.',
  family: 'Start the conversation with your family and Wali early. Their involvement protects and blesses the process.',
  vision: 'Reflect on where you want to live, your career and children, and write it down so you can discuss it openly.',
};

const opts = (a: string, b: string, c: string, d: string) => [
  { text: a, score: 3 },
  { text: b, score: 2 },
  { text: c, score: 1 },
  { text: d, score: 0 },
];

export const READINESS_QUESTIONS: ReadinessQuestion[] = [
  { id: 'deen1', category: 'deen', text: 'How consistent are you with your five daily prayers?',
    options: opts('I pray all five on time almost every day', 'I pray most of them most days', 'I pray some of them, I am working on it', 'I am only starting to build the habit') },
  { id: 'deen2', category: 'deen', text: 'How often do you connect with the Quran (reading, listening or study)?',
    options: opts('Daily', 'A few times a week', 'Occasionally', 'Rarely') },
  { id: 'deen3', category: 'deen', text: 'How comfortable are you leading your future household in Islamic values (or supporting your spouse in them)?',
    options: opts('Very comfortable and I already live by them', 'Fairly comfortable', 'I am still learning', 'I am not sure yet') },

  { id: 'fin1', category: 'finance', text: 'What is your current income situation?',
    options: opts('Stable income that can support a household', 'Stable income, would need to plan carefully', 'Irregular or still building income', 'No income at the moment') },
  { id: 'fin2', category: 'finance', text: 'Have you thought about Mahr and the costs of marriage and setting up a home?',
    options: opts('Yes, I have a clear plan and savings', 'I have a rough idea', 'I have only just started thinking about it', 'Not yet') },
  { id: 'fin3', category: 'finance', text: 'How do you handle money day to day?',
    options: opts('I budget and save regularly', 'I mostly stay within my means', 'I often spend more than I plan', 'I find money management difficult') },

  { id: 'emo1', category: 'emotional', text: 'When you disagree with someone close to you, what do you usually do?',
    options: opts('Stay calm, listen, and look for a fair solution', 'Try to stay calm but sometimes react', 'Withdraw or avoid the conversation', 'Get upset quickly and it escalates') },
  { id: 'emo2', category: 'emotional', text: 'How ready are you to compromise and put another person\'s needs alongside your own?',
    options: opts('Very ready, it comes naturally', 'Ready, with some effort', 'It is hard for me', 'I prefer things my way') },
  { id: 'emo3', category: 'emotional', text: 'How do you cope with stress and disappointment?',
    options: opts('Through dua, patience and healthy habits', 'I manage most of the time', 'I struggle but I am working on it', 'I find it very hard') },

  { id: 'fam1', category: 'family', text: 'Does your family know you are looking for marriage?',
    options: opts('Yes, and they support me', 'Yes, but we have not discussed details', 'Only some of them know', 'No, not yet') },
  { id: 'fam2', category: 'family', text: 'How ready are you to involve a Wali or family elder in the process?',
    options: opts('Ready from the very start', 'Ready after we get to know each other a little', 'Only close to a decision', 'I am not comfortable with it yet') },

  { id: 'vis1', category: 'vision', text: 'How clear are you about your plans after marriage (where to live, career, children)?',
    options: opts('Very clear and I can explain them', 'Mostly clear', 'I have only a few ideas', 'Not clear yet') },
];
