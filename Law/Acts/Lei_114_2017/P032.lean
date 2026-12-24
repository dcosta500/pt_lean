import Law.Common

/-!
# Lei 114/2017 (Orçamento do Estado para 2018), batch 032: art. 332

## Articles formalized
art. 332 (postponement of the start of effects of DL 137/2014 art. 13 n.º 2, as set by DL 137/2014 art. 86, to
1 January 2019). The single article of the batch is formalized; none is triaged.

## Modelling choices and readings
* DL 137/2014 art. 86 (read from the DB) says art. 13 n.º 2 "produz efeitos a partir de 1 de janeiro de 2016".
  Art. 332 says this "produção de efeitos ... é prorrogada até ao dia 1 de janeiro de 2019". The module reads the new
  date as the first day on which art. 13 n.º 2 has effect (inclusive), in the same sense as the original "a partir de".
* The content of DL 137/2014 art. 13 n.º 2 is not modelled; only whether it is in effect on a given date.
* `efeitosArt13n2Original` is the original text of art. 86, kept only to state the difference
  between the two rules. It is not the rule in force just before 2018: Lei 7-A/2016 art. 213 n.º 3
  had already put the start off to 1 January 2017. Lei 42/2016, the budget for 2017, is not in the
  DB, so another postponement, to 2018, is not confirmed.
* Later budgets put the start off again, year by year, to 1 January 2024: Lei 71/2018 art. 350, Lei
  2/2020 art. 429, Lei 75-B/2020 art. 444, Lei 12/2022 art. 337 and Lei 24-D/2022 art. 283 n.º 1.
  The module gives the rule of art. 332 alone.

## Findings
None.

## Left out
Whether art. 332 also affects dates already past when Lei 114/2017 entered into force, on 1 January
2018 (art. 333), is not decided. The theorem `janela_suprimida` only states on which dates the two
rules differ.
-/

namespace Law.Acts.Lei_114_2017.P032

open Law

/-- Source: DL 137/2014 [corpo] art. 86 (vigor 1900-01-01). Original start of effects of art. 13 n.º 2: 1 January 2016. -/
def inicioOriginal : Date := ⟨2016, 1, 1⟩

/-- Source: DL 137/2014 [corpo] art. 86 (vigor 1900-01-01). Art. 13 n.º 2 has effect on `t` under the original rule
("a partir de 1 de janeiro de 2016"). -/
def efeitosArt13n2Original (t : Date) : Bool := decide (inicioOriginal ≤ t)

/-- Source: Lei 114/2017 [corpo] art. 332 (vigor 1900-01-01). New start of effects of DL 137/2014 art. 13 n.º 2:
"prorrogada até ao dia 1 de janeiro de 2019". -/
def inicioProrrogado : Date := ⟨2019, 1, 1⟩

/-- Source: Lei 114/2017 [corpo] art. 332 (vigor 1900-01-01). DL 137/2014 art. 13 n.º 2 has effect on `t` only from
1 January 2019 (inclusive). -/
def efeitosArt13n2 (t : Date) : Bool := decide (inicioProrrogado ≤ t)

/-- The postponement only removes effects: whenever the extended rule applies, the original one did too. -/
theorem prorrogado_implica_original (t : Date) :
    efeitosArt13n2 t = true → efeitosArt13n2Original t = true := by
  simp only [efeitosArt13n2, efeitosArt13n2Original, decide_eq_true_eq]
  intro h
  show inicioOriginal.key ≤ t.key
  have : inicioProrrogado.key ≤ t.key := h
  simp [inicioOriginal, inicioProrrogado, Date.key] at *
  omega

/-- The two rules differ exactly on the dates from 1 January 2016 up to (not including) 1 January 2019. -/
theorem janela_suprimida (t : Date) :
    (efeitosArt13n2Original t = true ∧ efeitosArt13n2 t = false) ↔
      (inicioOriginal ≤ t ∧ t < inicioProrrogado) := by
  simp only [efeitosArt13n2, efeitosArt13n2Original, decide_eq_true_eq, decide_eq_false_iff_not]
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨h1, ?_⟩
    show t.key < inicioProrrogado.key
    have : ¬ inicioProrrogado.key ≤ t.key := h2
    omega
  · rintro ⟨h1, h2⟩
    refine ⟨h1, ?_⟩
    show ¬ inicioProrrogado.key ≤ t.key
    have : t.key < inicioProrrogado.key := h2
    omega

/-- From the original date to the new one there are three full calendar years (1096 days, 2016 being
a leap year). Art. 332 alone did not add them all: the start had been put off before. -/
theorem prorrogacao_dias : inicioProrrogado.toDays - inicioOriginal.toDays = 1096 := by decide

end Law.Acts.Lei_114_2017.P032
