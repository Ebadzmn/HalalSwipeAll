import { Stage4TopicKey } from './roadmap.interface';

export interface TopicQuestion {
  id: string;
  text: string;
  /** scale: options are ordered, closer choices align better. choice: same option = aligned. */
  kind: 'scale' | 'choice';
  options: string[];
  /** a clash on this question raises a visible warning (e.g. wanting vs not wanting children) */
  critical?: boolean;
  /** index of an "open / flexible" option, which is compatible with any other choice */
  flexIndex?: number;
}

export const TOPIC_TITLES: Record<Stage4TopicKey, string> = {
  deen: 'Deen',
  children: 'Children',
  finances: 'Finances',
  family: 'Family',
  livingArrangements: 'Living Arrangements',
  career: 'Career',
  conflict: 'Conflict Resolution',
  expectations: 'Expectations',
};

export const TOPIC_QUESTIONS: Record<Stage4TopicKey, TopicQuestion[]> = {
  deen: [
    { id: 'deen_prayer', kind: 'scale', text: 'What do you expect for prayer in your home?',
      options: ['All five prayers on time, together when possible', 'Five prayers, each at their own pace', 'Building up gradually, with mutual support'] },
    { id: 'deen_learning', kind: 'scale', text: 'How important is regular Islamic learning (study circles, courses)?',
      options: ['A core part of our weekly life', 'Important, a few times a month', 'Nice to have when time allows'] },
    { id: 'deen_guidance', kind: 'choice', text: 'When we face a religious question, what would we do first?',
      options: ['Ask a trusted scholar together', 'Research it ourselves, then consult a scholar', 'Ask our families first'] },
  ],
  children: [
    { id: 'child_want', kind: 'choice', critical: true, flexIndex: 2, text: 'Do you want children?',
      options: ['Yes, insha\'Allah', 'No', 'Open to discuss'] },
    { id: 'child_timeline', kind: 'scale', text: 'When would you like to start a family?',
      options: ['Soon after marriage', 'After 1-2 years', 'After 3 or more years'] },
    { id: 'child_school', kind: 'choice', flexIndex: 3, text: 'What kind of schooling do you prefer for children?',
      options: ['Islamic school', 'Mainstream school with Islamic upbringing at home', 'Homeschool', 'Open to discuss'] },
  ],
  finances: [
    { id: 'fin_mahr', kind: 'scale', text: 'How do you see Mahr?',
      options: ['A meaningful amount agreed on together', 'Moderate and simple, following the Sunnah', 'Symbolic'] },
    { id: 'fin_household', kind: 'choice', flexIndex: 3, text: 'How should household money be managed?',
      options: ['One shared account', 'Separate accounts with shared expenses', 'The husband manages and the wife keeps her own', 'Open to discuss'] },
    { id: 'fin_saving', kind: 'scale', text: 'How do you approach saving and spending?',
      options: ['Strict budget, save first', 'Balanced', 'Flexible, enjoy the present'] },
  ],
  family: [
    { id: 'fam_inlaws', kind: 'scale', text: 'How involved should extended family be in our daily life?',
      options: ['Very involved, we see them most days', 'Regularly, weekly visits', 'Occasionally, on special occasions'] },
    { id: 'fam_decisions', kind: 'choice', text: 'Who makes big family decisions?',
      options: ['The two of us, with family advice', 'The two of us, privately', 'We consult elders and follow their guidance'] },
  ],
  livingArrangements: [
    { id: 'liv_where', kind: 'choice', critical: true, flexIndex: 2, text: 'Where do you want to live after marriage?',
      options: ['With family', 'Our own home', 'Flexible at first, own home later'] },
    { id: 'liv_reloc', kind: 'choice', critical: true, flexIndex: 2, text: 'Would you relocate for marriage?',
      options: ['Yes, to another city or country', 'No, I want to stay where I am', 'Open to discuss'] },
  ],
  career: [
    { id: 'car_wife', kind: 'choice', critical: true, flexIndex: 2, text: 'What are your expectations about the wife working after marriage?',
      options: ['She works or builds a career', 'She focuses on the home', 'Open to discuss'] },
    { id: 'car_balance', kind: 'scale', text: 'How much would work take priority over family time?',
      options: ['Family always first', 'Balanced', 'Career ambition is a big priority'] },
  ],
  conflict: [
    { id: 'con_style', kind: 'choice', text: 'When we disagree, what works best?',
      options: ['Talk it through calmly right away', 'Take time to cool down, then talk', 'Involve a trusted elder early'] },
    { id: 'con_elders', kind: 'scale', text: 'How comfortable are you involving family or an imam in a serious disagreement?',
      options: ['Very comfortable', 'Only if we cannot resolve it ourselves', 'I prefer to keep it between us'] },
  ],
  expectations: [
    { id: 'exp_roles', kind: 'scale', text: 'How do you see household roles?',
      options: ['Clearly defined traditional roles', 'Shared with some defined roles', 'Fully shared and flexible'] },
    { id: 'exp_time', kind: 'scale', text: 'How much time together and communication do you expect each day?',
      options: ['A lot, we share most of the day', 'A good amount, evenings and weekends', 'Moderate, we also need our own space'] },
  ],
};

export type AlignmentLabel = 'ALIGNED' | 'CLOSE' | 'DIFFERENT' | 'CONFLICT';

/** 0-100 alignment between two answers for one question */
export function questionAlignment(q: TopicQuestion, a: number, b: number): number {
  if (a === b) return 100;
  if (q.flexIndex !== undefined && (a === q.flexIndex || b === q.flexIndex)) return 70;
  if (q.kind === 'choice') return 0;
  const d = Math.abs(a - b);
  return d === 1 ? 60 : d === 2 ? 20 : 0;
}

export function labelFor(alignment: number): AlignmentLabel {
  if (alignment >= 85) return 'ALIGNED';
  if (alignment >= 55) return 'CLOSE';
  if (alignment >= 25) return 'DIFFERENT';
  return 'CONFLICT';
}
