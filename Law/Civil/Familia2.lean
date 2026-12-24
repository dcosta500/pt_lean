import Law.Common

/-!
# Código Civil — family and succession, remaining rules: impedimentos and anulação do casamento,
# divórcio, filiação (concepção, prazos das acções), responsabilidades parentais, adoção (prazos),
# indignidade, testamento (capacidade, formas especiais, revogação, legados, substituição pupilar)

## What is formalized (all `DL 47344/1966 [anexo]`, text read from `data/dre.sqlite3`, latest vigor)
* **Impedimentos** (1601.º, 1602.º, 1604.º, 1609.º n.º 1, 1639.º n.º 1, 1582.º): classification of
  impediments, collateral-degree severity, dispensability, standing of relatives.
* **Anulação do casamento** — prazos: 1643.º n.º 1 a)–c), n.ºs 2–3; 1644.º; 1645.º; 1646.º.
* **Divórcio / separação**: 1781.º a), 1794.º, 1795.º-D n.ºs 1–2.
* **Concepção e presunção de paternidade**: 1798.º, 1799.º n.º 1, 1800.º n.º 1, 1828.º, 1829.º n.º 1, 1834.º n.º 1, 1840.º n.º 1.
* **Acções de filiação**: 1817.º n.ºs 1, 3 b) (and 1873.º), 1842.º n.º 1 c), 1850.º n.º 1, 1860.º n.ºs 3–4,
  1861.º n.º 2 a)–b).
* **Responsabilidades parentais**: 1889.º n.º 1 h), m), 1893.º n.ºs 1–3, 1916.º n.º 2, and
  CC 122.º, 125.º n.º 1 b) (re-stated locally).
* **Adoção**: 1980.º n.º 2 (re-stated), 1981.º n.º 1 a), n.º 3 c), 1991.º n.ºs 1–2.
* **Indignidade**: 2034.º a)–c), 2035.º n.º 1, 2036.º n.º 1; with 2201.º and 2308.º n.ºs 1–2.
* **Testamento**: 2189.º a), 2191.º, 2222.º n.ºs 1–2, 2278.º, 2297.º, 2298.º, 2300.º, 2313.º n.ºs 1–2;
  legítima 2156.º–2161.º re-stated locally (in sixths).

Time units: **months** (ℕ) for deadlines stated in months/years, ages in months (majority = 216);
**days** (ℤ) for the 1798.º-family rules. Calendar-month arithmetic is abstracted to counting months.
With no dates, the end of every period to sue is the nominal one: CC 279.º e) and 296.º, which pass
it from a Sunday, a holiday or the judicial holidays, are not applied.

## FINDINGS
* `three_year_cap_binds_iff`, `others_deadline_before_own`: in 1643.º n.º 1 a) (menoridade) the
  "nunca depois da maioridade" cap cuts the third parties' 3-year window exactly when the marriage was
  celebrated after the minor turned 15 (month precision); third parties' deadline always ends strictly before the minor's own one.
* `bigamy_window_lost_iff`: 1643.º n.º 3 suspends the bigamy annulment while the action on the first
  marriage is pending, "sem prejuízo" of the c) deadline (dissolution + 6 months): the annulment can
  still be filed iff the celebration precedes the pending action or the pending action ends by the
  deadline — otherwise the right is lost without ever having been exercisable after the suspension.
* `lit1644_penalizes_ignorance`, `max1644_monotone`, `readings1644_agree_iff`: read literally,
  1644.º gives a spouse who *ignored* the marriage only 6 months from knowledge, which is less than
  the 3 years of one who knew from the start whenever knowledge comes < 30 months after the wedding;
  the "whichever is later" reading never penalizes ignorance; the readings agree iff knowledge comes
  ≥ 30 months after the celebration.
* `collateral_severity_antitone`, `impediment_relatives_have_standing`, `dispensavel_not_dirimente`:
  impediment severity decreases with the collateral degree (2.º dirimente, 3.º impediente dispensável,
  ≥ 4.º none); a collateral degree that is an impediment (≤ 3.º) is within the 1639.º standing limit
  (4.º) and the 1582.º limit (6.º) — plain arithmetic (3 ≤ 4 ≤ 6); note that only the 2.º degree
  (dirimente) grounds an annulment at all, 1639.º being limited to dirimentes; the impediments
  1609.º allows to dispense are never dirimentes (true by the classification encoded in
  `dirimente`/`dispensavel`, a consistency check rather than a discovery).
* `separation_route_slower`: a unilateral divorce obtained by conversion of a separação judicial
  founded on 1 year of separação de facto (1794.º, 1795.º-D n.º 1) needs ≥ 2 years of separation,
  twice the direct route of 1781.º a).
* `window120_never_typical`: the 120-day legal conception window of 1798.º can never coincide with
  the 121 gestation lengths 1800.º treats as normal (180..300), whatever the day-counting convention.
* `r1_1828`, `r1_1829`, `r1_1834`, `r0_1828`, `r0_1829`, `offset_coherent_iff`: counting the
  "trezentos dias que precederam o nascimento" with the day before birth as day 1 (gestation
  181..300) makes the 180-day rule of 1828.º/1840.º, the 300-day rule of 1829.º and the 300-day rule
  of 1834.º match **exactly** the statement "the whole/some legal conception period lies before/after
  the event"; counting from the day of birth (180..299) mismatches both by one day; and the first
  convention is the **only** offset coherent with 1828.º.
* `prior_pregnancy_empties`: read literally, 1799.º n.º 1 leaves no legal conception period at all
  when the earlier pregnancy ended ≤ 181 days before the birth — only the 1800.º action can then fix
  the date.
* `n3b_cliff`, `max1817_window_ge36`: literally, 1817.º n.º 3 b) (3 years from knowledge "após o
  decurso do prazo previsto no n.º 1") gives a child who learns the relevant facts shortly *before*
  age 28 less time (< 36 months) than one who learns them *after* 28 — a cliff; the "max" reading
  guarantees ≥ 36 months for any knowledge date.
* `perfilhacao_windows_disjoint`: in 1861.º n.º 2 the parents'/tutor's 1-year window (from the
  perfilhação) always closes before the minor who perfilhou at ≤ 16 can act himself (from majority).
* `lease_m_subsumed_iff`: the "prazo superior a seis anos" authorisation of 1889.º n.º 1 m) adds
  nothing to 1889.º n.º 1 h) (obligations to be performed after majority) exactly when the child is
  ≥ 12 years old: it only has independent bite for leases made before the child turns 12.
* `art1893_unbounded`, `art125_bounded`: an act of the parents violating 1889.º can be annulled at
  any time (1893.º n.º 2, knowledge in the last 6 months), unlike the minor's own acts (125.º n.º 1 b),
  hard limit majority + 12 months).
* `parent_inaction_meaningful_iff`, `rejection_branch_vacuous`: under 1916.º n.º 2 parents may ask
  to lift an inhibition only after 1 year; hence in 1981.º n.º 3 c) the condition "aqueles não tenham
  solicitado o levantamento" is vacuous in the 6-month branch (decision rejecting a lifting request)
  and only bites in the 18-month branch (parents had months 12–18).
* `revision_e_void_iff`, `revision_e_void_possible`: 1991.º n.º 1 c) (adoptee, 6 months after
  majority) can expire before the adoption decree exists, since 1980.º n.º 2 only requires < 18 at the
  date of the *requerimento*.
* `revisionAB_open_iff`: the 1991.º n.º 1 a)/b) revision (6 months from knowledge/cessation, capped at
  3 years from trânsito by n.º 2, and — modelling choice — only after the trânsito) can be filed iff
  knowledge/cessation comes no earlier than 6 months before and no later than 36 months after trânsito.
* `cumulative2036_defeats_2035`, `alt2036_12_months`: the 2036.º n.º 1 deadlines must be alternative
  (latest of 2 years from opening / 1 year from conviction): under the cumulative reading a conviction
  more than 2 years after opening — which 2035.º n.º 1 expressly admits — could never ground a
  declaration of indignity.
* `anulacao_outlasts_indignidade`: for 2034.º c) facts (dolo inducing the testament), the annulment
  of the disposition under 2201.º/2308.º n.º 2 is available at least as long as the indignity action
  (both counted from the same knowledge date, which is assumed to be at/after the opening; 2308.º
  n.º 3 suspension/interruption ignored). The conjunct `dl2308Anul ≤ dl2308Nul` is a bare comparison of
  the two 2308.º periods: nullity is *not* an available remedy for dolo (2201.º makes it anulável).
* `pupilar_no_legitima`, `pupilar_old_law_conflict`, `pupilar_annullable_marriage_conflict`,
  `quasePupilar_spouse_legitima`: **if** the minor's marriage respected the current 1601.º a) (18),
  a pupilar substitution (2297.º) — which by 2300.º may cover even goods received as legítima — only
  takes effect when the child leaves no legitimary heir at all, so it does not collide with
  2156.º–2161.º. That hypothesis (`marriageLawful`) is a real assumption, not a consequence of the law:
  a marriage contracted in breach of 1601.º a) is merely anulável (1631.º a)), produces effects until
  annulled (1632.º) and can be validated (1633.º n.º 1 a)); and marriages at 16–17 celebrated before
  2025-04-02 subsist. In those cases the minor's spouse still has a 1/2 legítima and the collision
  remains (`pupilar_annullable_marriage_conflict`, same witness as the pre-2025 rule). The
  quase-pupilar substitution (2298.º, no age limit) still coexists with a spouse's 1/2 legítima.
* `restart2222_ge_suspend`: 2222.º n.º 2 ("contar-se por inteiro") gives the special testament
  strictly longer life than a suspension reading whenever the new impediment arises after the first
  ceased.
* `later_wins`, `earlier_irrelevant`, `same_date_contradiction_void`: 2313.º as a resolver per asset:
  a strictly later disposition always prevails, strictly earlier ones never matter, and two
  contradictory dispositions of the same date cancel out.
* `rateio_fits`, `rateio_le_legacy`, `rateio_mono`: the pro-rata reduction of 2278.º (floored to
  cents) never exceeds the estate, never pays more than a legacy, and is monotone in the estate.

## Left out
* Purely procedural/registry rules (1610.º–1626.º, 1651.º ff.), qualitative grounds (1635.º–1638.º,
  1781.º d), 1871.º presumptions), property-regime articles (other modules), tutela (1921.º ff.).
* 1605.º (prazo internupcial), 1612.º, 1649.º, 132.º–133.º, 1786.º, 1787.º, 2318.º–2319.º are revoked
  in the consolidated text and are not used (only mentioned in comparisons).
* Adoption ages of 1979.º and the legítima/intestate tables are formalized in `Law/Civil/FamiliaSucessoes.lean`;
  here 1980.º n.º 2 and 2156.º–2161.º are only re-stated as needed.
-/

namespace Law.Civil.Familia2

/-! ## 0. General part re-stated -/

/-- Source: DL 47344/1966 [anexo] art. 122 (vigor 1978-04-01) "É menor quem não tiver ainda
completado dezoito anos de idade." Ages in months. -/
def majority : Nat := 18 * 12

/-- Source: DL 47344/1966 [anexo] art. 125 n.º 1 b) (vigor 2025-04-02) "A requerimento do próprio
menor, no prazo de um ano a contar da sua maioridade". Returns whether filing at age `t` (months)
is admissible. -/
def adm125b (t : Nat) : Prop := t ≤ majority + 12

/-! ## 1. Impedimentos (1601.º, 1602.º, 1604.º, 1609.º, 1639.º) -/

inductive Impedimento
  | idade | demencia | casamentoAnterior                                   -- 1601
  | parentescoRecta | respParentais | colateral2 | afinidadeRecta | homicidio -- 1602
  | colateral3 | tutela | pronuncia                                        -- 1604
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 1601 (vigor 2025-04-02) "São impedimentos dirimentes …";
art. 1602 (vigor 1900-01-01) "São também dirimentes …"; art. 1604 (vigor 2025-04-02) "São
impedimentos impedientes … c) O parentesco no terceiro grau da linha colateral; d) O vínculo de
tutela …; f) A pronúncia do nubente pelo crime de homicídio doloso". -/
def dirimente : Impedimento → Bool
  | .colateral3 | .tutela | .pronuncia => false
  | _ => true

/-- Source: DL 47344/1966 [anexo] art. 1609 n.º 1 (vigor 2025-04-02) "São susceptíveis de dispensa
os impedimentos seguintes: a) O parentesco no terceiro grau da linha colateral; b) O vínculo de
tutela, curatela ou administração legal de bens, se as respectivas contas estiverem já aprovadas".
Modelling choice: 1609.º b) still says "curatela" while 1604.º d) now says "acompanhamento de maior";
both are lumped in `.tutela`. -/
def dispensavel (i : Impedimento) (contasAprovadas : Bool) : Bool :=
  match i with
  | .colateral3 => true
  | .tutela => contasAprovadas
  | _ => false

theorem dispensavel_not_dirimente (i : Impedimento) (c : Bool) :
    dispensavel i c = true → dirimente i = false := by
  cases i <;> cases c <;> decide

/-- Severity of collateral kinship of degree `d` (≥ 2): 2 = dirimente (1602.º c)), 1 = impediente
dispensável (1604.º c), 1609.º n.º 1 a)), 0 = none.
Source: DL 47344/1966 [anexo] art. 1602 c) (vigor 1900-01-01); art. 1604 c) (vigor 2025-04-02);
art. 1609 n.º 1 a) (vigor 2025-04-02). -/
def collateralSeverity (d : Nat) : Nat := if d = 2 then 2 else if d = 3 then 1 else 0

theorem collateral_severity_antitone (d d' : Nat) (h2 : 2 ≤ d) (h : d ≤ d') :
    collateralSeverity d' ≤ collateralSeverity d := by
  unfold collateralSeverity; (repeat' split) <;> omega

/-- Source: DL 47344/1966 [anexo] art. 1639 n.º 1 (vigor 2019-02-10) "os cônjuges, ou qualquer
parente deles na linha recta ou até ao quarto grau da linha colateral". -/
def standing1639Collateral (d : Nat) : Prop := d ≤ 4

/-- Source: DL 47344/1966 [anexo] art. 1582 (vigor 1900-01-01) "até ao sexto grau na colateral". -/
def kinshipEffective (d : Nat) : Prop := d ≤ 6

/-- Arithmetic consistency check (3 ≤ 4 ≤ 6): a collateral degree that is an impediment lies within
the 1639.º n.º 1 standing limit and the 1582.º limit. `d` here is a degree of collateral kinship to a
spouse; 1639.º only concerns dirimentes (degree 2), so degree 3 matters for 1582.º only. -/
theorem impediment_relatives_have_standing (d : Nat) (h : 0 < collateralSeverity d) :
    standing1639Collateral d ∧ kinshipEffective d := by
  unfold collateralSeverity at h; unfold standing1639Collateral kinshipEffective
  by_cases a : d = 2
  · omega
  · by_cases b : d = 3
    · omega
    · simp [a, b] at h

/-! ## 2. Prazos da acção de anulação (1643.º–1646.º). Time in months. -/

/-- Own action of the minor: "até seis meses depois de ter atingido a maioridade".
Source: DL 47344/1966 [anexo] art. 1643 n.º 1 a) (vigor 2019-02-10). `b` = birth (month). -/
def dlOwnMinor (b : Nat) : Nat := b + majority + 6

/-- Third parties: "dentro dos três anos seguintes à celebração do casamento, mas nunca depois da
maioridade". Source: DL 47344/1966 [anexo] art. 1643 n.º 1 a) (vigor 2019-02-10). `c` = celebration. -/
def dlOtherMinor (b c : Nat) : Nat := min (c + 36) (b + majority)

theorem others_deadline_before_own (b c : Nat) : dlOtherMinor b c < dlOwnMinor b := by
  unfold dlOtherMinor dlOwnMinor majority; omega

/-- **Finding**: the majority cap binds (third parties get less than 3 years) iff the marriage was
celebrated when the minor was older than 15 years (180 months). -/
theorem three_year_cap_binds_iff (b c : Nat) :
    dlOtherMinor b c < c + 36 ↔ b + 180 < c := by
  unfold dlOtherMinor majority; omega

/-- Source: DL 47344/1966 [anexo] art. 1643 n.º 1 c) (vigor 2019-02-10) "Nos outros casos, até seis
meses depois da dissolução do casamento"; n.º 3 "a acção de anulação fundada na existência de
casamento anterior não dissolvido não pode ser instaurada, nem prosseguir, enquanto estiver pendente
acção de declaração de nulidade ou anulação do primeiro casamento do bígamo". Filing at `t` for a
marriage celebrated at `c`, dissolved at `dis`, with the other action pending in `[p0, p1)`. -/
def canFileBigamy (c dis p0 p1 t : Nat) : Prop :=
  c ≤ t ∧ t ≤ dis + 6 ∧ ¬ (p0 ≤ t ∧ t < p1)

/-- **Finding**: there is some admissible filing date iff the celebration precedes the pending action
or the pending action ends by the 1643.º n.º 1 c) deadline. -/
theorem bigamy_window_lost_iff (c dis p0 p1 : Nat) (hc : c ≤ dis + 6) :
    (∃ t, canFileBigamy c dis p0 p1 t) ↔ (c < p0 ∨ p1 ≤ dis + 6) := by
  unfold canFileBigamy
  constructor
  · rintro ⟨t, h1, h2, h3⟩; omega
  · intro h
    rcases h with h | h
    · exact ⟨c, by omega, hc, by omega⟩
    · by_cases hp : p0 ≤ c ∧ c < p1
      · exact ⟨max c p1, by omega, by omega, by omega⟩
      · exact ⟨c, Nat.le_refl _, hc, hp⟩

/-- Literal reading. Source: DL 47344/1966 [anexo] art. 1644 (vigor 1900-01-01) "só pode ser
instaurada dentro dos três anos subsequentes à celebração do casamento ou, se este era ignorado do
requerente, nos seis meses seguintes ao momento em que dele teve conhecimento". -/
def dl1644Lit (c k : Nat) (ignored : Bool) : Nat := if ignored then k + 6 else c + 36

/-- "Whichever is later" reading of art. 1644 (same source). -/
def dl1644Max (c k : Nat) (ignored : Bool) : Nat := if ignored then max (c + 36) (k + 6) else c + 36

/-- **Finding**: literally, ignorance of the marriage is penalized when knowledge comes early. -/
theorem lit1644_penalizes_ignorance (c k : Nat) (h : k < c + 30) :
    dl1644Lit c k true < dl1644Lit c k false := by
  unfold dl1644Lit; simp; omega

theorem max1644_monotone (c k : Nat) : dl1644Max c k false ≤ dl1644Max c k true := by
  unfold dl1644Max; simp; omega

theorem readings1644_agree_iff (c k : Nat) :
    dl1644Lit c k true = dl1644Max c k true ↔ c + 30 ≤ k := by
  unfold dl1644Lit dl1644Max; simp; omega

/-- Source: DL 47344/1966 [anexo] art. 1645 (vigor 1900-01-01) "caduca, se não for instaurada
dentro dos seis meses subsequentes à cessação do vício". -/
def dl1645 (cessation : Nat) : Nat := cessation + 6

/-- Source: DL 47344/1966 [anexo] art. 1646 (vigor 1900-01-01) "dentro do ano posterior à
celebração do casamento". -/
def dl1646 (c : Nat) : Nat := c + 12

/-- Vícios (1645.º) vs falta de vontade (1644.º): a coercion lasting more than 30 months after the
wedding gives the victim more time under 1645.º than any non-ignorant claimant has under 1644.º. -/
theorem vicio_outlasts_falta_vontade (c s : Nat) (h : c + 30 < s) :
    dl1644Max c s false < dl1645 s := by
  unfold dl1644Max dl1645; simp; omega

/-! ## 3. Divórcio (1781.º a), 1794.º, 1795.º-D) -/

/-- Source: DL 47344/1966 [anexo] art. 1781 a) (vigor 2008-11-30) "A separação de facto por um ano
consecutivo". Separation began at `s`; ground available at `t`. -/
def ground1781a (s t : Nat) : Prop := s + 12 ≤ t

/-- Source: DL 47344/1966 [anexo] art. 1795-D n.ºs 1–2 (vigor 2008-11-30) "Decorrido um ano sobre o
trânsito em julgado da sentença que tiver decretado a separação … qualquer deles pode requerer que a
separação seja convertida em divórcio. … Se a conversão for requerida por ambos os cônjuges, não é
necessário o decurso do prazo". -/
def conv1795D (tj t : Nat) (both : Bool) : Prop := both = true ∨ tj + 12 ≤ t

/-- **Finding**: via 1794.º the separation itself needs the 1781.º a) ground; unilateral conversion
then needs another year, so the separation route never yields a unilateral divorce before 2 years of
separation, while the direct route needs one. -/
theorem separation_route_slower (s tj t : Nat) (hsep : ground1781a s tj) (hconv : conv1795D tj t false)
    : ground1781a s t ∧ s + 24 ≤ t := by
  unfold ground1781a at *; unfold conv1795D at hconv; simp at hconv; omega

/-! ## 4. Período legal da concepção (1798.º–1800.º) and presumptions (1828.º, 1829.º, 1834.º).
Days as integers; `g` = gestation length in days (birth day − conception day). -/

/-- Reading R1 (day before birth = 1st of the 300 days): first 120 of those days = gestation 181..300.
Source: DL 47344/1966 [anexo] art. 1798 (vigor 1978-04-01) "O momento da concepção do filho é fixado
… dentro dos primeiros cento e vinte dias dos trezentos que precederam o seu nascimento". -/
def legalR1 (g : Int) : Prop := 181 ≤ g ∧ g ≤ 300

/-- Reading R0 (birth day counted as day 0): gestation 180..299. Same source. -/
def legalR0 (g : Int) : Prop := 180 ≤ g ∧ g ≤ 299

/-- Generic offset reading: the 120-day window starts at gestation `o`. -/
def legalO (o g : Int) : Prop := o ≤ g ∧ g ≤ o + 119

/-- Source: DL 47344/1966 [anexo] art. 1800 n.º 1 (vigor 1978-04-01) "provar que o período de
gestação do filho foi inferior a cento e oitenta dias ou superior a trezentos". Normal gestations. -/
def typical1800 (g : Int) : Prop := 180 ≤ g ∧ g ≤ 300

/-- **Finding**: no 120-day window contains all 121 normal gestation lengths of 1800.º. -/
theorem window120_never_typical (o : Int) : ∃ g, typical1800 g ∧ ¬ legalO o g := by
  unfold typical1800 legalO
  by_cases h : o ≤ 180
  · exact ⟨300, by omega, by omega⟩
  · exact ⟨180, by omega, by omega⟩

/-- Whole legal conception period before day 0 (wedding at day 0, birth at `t`). -/
theorem allBefore (o t : Int) : (∀ g, legalO o g → t - g < 0) ↔ t < o := by
  unfold legalO
  constructor
  · intro h; have := h o ⟨Int.le_refl _, by omega⟩; omega
  · intro h g hg; omega

theorem allAfter (o t : Int) : (∀ g, legalO o g → 0 < t - g) ↔ o + 119 < t := by
  unfold legalO
  constructor
  · intro h; have := h (o + 119) ⟨by omega, Int.le_refl _⟩; omega
  · intro h g hg; omega

theorem someBefore (o t : Int) : (∃ g, legalO o g ∧ t - g ≤ 0) ↔ t ≤ o + 119 := by
  unfold legalO
  constructor
  · rintro ⟨g, hg, h⟩; omega
  · intro h; exact ⟨o + 119, ⟨by omega, Int.le_refl _⟩, by omega⟩

/-- Source: DL 47344/1966 [anexo] art. 1828 (vigor 1978-04-01) "filho nascido dentro dos cento e
oitenta dias posteriores à celebração do casamento"; art. 1840 n.º 1 (vigor 1978-04-01) idem. -/
def within180 (t : Int) : Prop := t ≤ 180

/-- Source: DL 47344/1966 [anexo] art. 1829 n.º 1 (vigor 1978-04-01) "se o nascimento do filho
ocorrer passados trezentos dias depois de finda a coabitação dos cônjuges". -/
def after300 (t : Int) : Prop := 300 < t

/-- Source: DL 47344/1966 [anexo] art. 1834 n.º 1 (vigor 1978-04-01) "dentro dos trezentos dias após
a sua dissolução". -/
def within300 (t : Int) : Prop := t ≤ 300

/-- 1828.º: under R1, "born within 180 days of the wedding" ⇔ the whole legal conception period
precedes the wedding. -/
theorem r1_1828 (t : Int) : (∀ g, legalR1 g → t - g < 0) ↔ within180 t := by
  have := allBefore 181 t; unfold legalO at this; unfold legalR1 within180; constructor
  · intro h; exact (by have := this.1 (fun g hg => h g ⟨hg.1, by omega⟩); omega)
  · intro h g hg; exact this.2 (by omega) g ⟨hg.1, by omega⟩

/-- 1829.º: under R1, "born more than 300 days after cohabitation ended" ⇔ the whole legal period
is after it. -/
theorem r1_1829 (t : Int) : (∀ g, legalR1 g → 0 < t - g) ↔ after300 t := by
  have := allAfter 181 t; unfold legalO at this; unfold legalR1 after300; constructor
  · intro h; exact (by have := this.1 (fun g hg => h g ⟨hg.1, by omega⟩); omega)
  · intro h g hg; exact this.2 (by omega) g ⟨hg.1, by omega⟩

/-- 1834.º: under R1, "born within 300 days after dissolution" ⇔ some legal conception day falls
within the first marriage. -/
theorem r1_1834 (t : Int) : (∃ g, legalR1 g ∧ t - g ≤ 0) ↔ within300 t := by
  have := someBefore 181 t; unfold legalO at this; unfold legalR1 within300; constructor
  · rintro ⟨g, hg, h⟩; exact (by have := this.1 ⟨g, ⟨hg.1, by omega⟩, h⟩; omega)
  · intro h; obtain ⟨g, hg, h'⟩ := this.2 (by omega); exact ⟨g, ⟨hg.1, by omega⟩, h'⟩

/-- Under R0, the 1828.º equivalence is off by one day. -/
theorem r0_1828 (t : Int) : (∀ g, legalR0 g → t - g < 0) ↔ t ≤ 179 := by
  have := allBefore 180 t; unfold legalO at this; unfold legalR0; constructor
  · intro h; exact (by have := this.1 (fun g hg => h g ⟨hg.1, by omega⟩); omega)
  · intro h g hg; exact this.2 (by omega) g ⟨hg.1, by omega⟩

theorem r0_1829 (t : Int) : (∀ g, legalR0 g → 0 < t - g) ↔ 299 < t := by
  have := allAfter 180 t; unfold legalO at this; unfold legalR0; constructor
  · intro h; exact (by have := this.1 (fun g hg => h g ⟨hg.1, by omega⟩); omega)
  · intro h g hg; exact this.2 (by omega) g ⟨hg.1, by omega⟩

/-- **Finding**: the only 120-day window offset that makes 1828.º's "180 dias" exactly the condition
"whole conception period before the wedding" is gestation start 181 (R1); with it, 1829.º's 300 also
matches exactly (`r1_1829`). -/
theorem offset_coherent_iff (o : Int) :
    (∀ t, (∀ g, legalO o g → t - g < 0) ↔ within180 t) ↔ o = 181 := by
  unfold within180
  constructor
  · intro h
    have h1 := (allBefore o 180).1 ((h 180).2 (Int.le_refl _))
    have h2 : ¬ (181 : Int) < o := fun hc => by
      have := (h 181).1 ((allBefore o 181).2 hc); omega
    omega
  · intro ho t; rw [allBefore]; omega

/-- Literal 1799.º n.º 1: days up to the end of an earlier pregnancy (`p` days before birth) are not
considered. Modelling choices: reading R1, and the day of the earlier parto/interrupção itself is
excluded ("até" read inclusively), so conception must be strictly after it (`g < p`). Source: DL 47344/1966 [anexo] art. 1799 n.º 1 (vigor 1978-04-01) "não são considerados
para a determinação do momento da concepção os dias que tiverem decorrido até à interrupção da
gravidez ou ao parto". -/
def legal1799 (p g : Int) : Prop := legalR1 g ∧ g < p

/-- **Finding**: the literal legal period is empty iff the other pregnancy ended ≤ 181 days before. -/
theorem prior_pregnancy_empties (p : Int) : (¬ ∃ g, legal1799 p g) ↔ p ≤ 181 := by
  unfold legal1799 legalR1
  constructor
  · intro h; exact Classical.byContradiction fun hc => h ⟨181, ⟨by omega, by omega⟩, by omega⟩
  · rintro h ⟨g, ⟨h1, h2⟩, h3⟩; omega

/-! ## 5. Acções de filiação (1817.º, 1842.º, 1860.º, 1861.º). Ages in months. -/

/-- Source: DL 47344/1966 [anexo] art. 1817 n.º 1 (vigor 2025-04-02) "só pode ser proposta durante a
menoridade do investigante ou nos 10 anos posteriores à sua maioridade" (applied to paternity by
art. 1873, vigor 1978-04-01); art. 1842 n.º 1 c) (vigor 2025-04-02) "até 10 anos depois de haver
atingido a maioridade". -/
def base1817 : Nat := majority + 120

/-- Literal: n.º 3 b) applies only to knowledge after the n.º 1 period.
Source: DL 47344/1966 [anexo] art. 1817 n.º 3 b) (vigor 2025-04-02) "Quando o investigante tenha tido
conhecimento, após o decurso do prazo previsto no n.º 1, de factos ou circunstâncias que justifiquem a
investigação" (3 years, n.º 3). `k` = knowledge age. -/
def dl1817Lit (k : Nat) : Nat := if base1817 < k then k + 36 else base1817

/-- "Max" reading (same source, and 1842.º n.º 1 c) "ou posteriormente, dentro de 3 anos"). -/
def dl1817Max (k : Nat) : Nat := max base1817 (k + 36)

/-- **Finding**: literal cliff — knowledge in the 3 years before age 28 leaves less time than any
knowledge after 28. -/
theorem n3b_cliff (k k' : Nat) (h1 : base1817 - 36 < k) (h2 : k ≤ base1817) (h3 : base1817 < k') :
    dl1817Lit k - k < dl1817Lit k' - k' := by
  unfold dl1817Lit at *; unfold base1817 majority at *; (repeat' split) <;> omega

theorem max1817_window_ge36 (k : Nat) : 36 ≤ dl1817Max k - k := by
  unfold dl1817Max; omega

theorem max1817_ge_lit (k : Nat) : dl1817Lit k ≤ dl1817Max k := by
  unfold dl1817Lit dl1817Max; split <;> omega

/-- Source: DL 47344/1966 [anexo] art. 1850 n.º 1 (vigor 2019-02-10) "Têm capacidade para perfilhar
os indivíduos com mais de 16 anos". Age in months, read as strictly more than 192 months. -/
def capPerfilhar (a : Nat) : Prop := 16 * 12 < a

/-- Source: DL 47344/1966 [anexo] art. 1861 n.º 2 (vigor 2025-04-02) "a) Da data da perfilhação,
quando intentada pelos pais, tutor …; b) Da maioridade, quando intentada pelo que perfilhou antes da
idade exigida por lei" (one year). Ages in months of the perfilhante; perfilhação at `a`. -/
def win1861a (a t : Nat) : Prop := a ≤ t ∧ t ≤ a + 12
def win1861b (t : Nat) : Prop := majority ≤ t ∧ t ≤ majority + 12

/-- **Finding**: the parents' window and the perfilhante's own window are disjoint and sequential. -/
theorem perfilhacao_windows_disjoint (a t t' : Nat) (ha : ¬ capPerfilhar a)
    (h1 : win1861a a t) (h2 : win1861b t') : t + 12 ≤ t' := by
  unfold capPerfilhar at ha; unfold win1861a at h1; unfold win1861b majority at h2; omega

/-- Source: DL 47344/1966 [anexo] art. 1860 n.ºs 3–4 (vigor 2025-04-02) "caduca no prazo de um ano a
contar do momento em que o perfilhante teve conhecimento do erro ou em que cessou a coação. … Se o
perfilhante for menor …, a ação não caduca sem ter decorrido um ano sobre a maioridade". -/
def dl1860 (k : Nat) (minor : Bool) : Nat := if minor then max (k + 12) (majority + 12) else k + 12

/-- For a minor perfilhante, the error/coercion action never closes before the incapacity action. -/
theorem error_ge_incapacity (k t : Nat) (h : win1861b t) : t ≤ dl1860 k true := by
  unfold win1861b at h; unfold dl1860; simp; omega

/-! ## 6. Responsabilidades parentais (1877.º, 1889.º, 1893.º, 1916.º) -/

/-- Source: DL 47344/1966 [anexo] art. 1889 n.º 1 h) (vigor 1995-03-01) "Contrair obrigações cujo
cumprimento se deva verificar depois da maioridade". A lease of `L` months granted when the child is
`a` months old binds the child (as lessor) until `a + L`. -/
def needsAuthH (a L : Nat) : Prop := majority < a + L

/-- Source: DL 47344/1966 [anexo] art. 1889 n.º 1 m) (vigor 1995-03-01) "Locar bens, por prazo
superior a seis anos". -/
def needsAuthM (L : Nat) : Prop := 72 < L

/-- **Finding**: m) is subsumed by h) exactly for children aged ≥ 12 years. -/
theorem lease_m_subsumed_iff (a : Nat) : (∀ L, needsAuthM L → needsAuthH a L) ↔ 144 ≤ a := by
  unfold needsAuthM needsAuthH majority
  constructor
  · intro h; exact Classical.byContradiction fun hc => by have := h 73 (by omega); omega
  · intro h L hL; omega

/-- Source: DL 47344/1966 [anexo] art. 1893 n.ºs 1–2 (vigor 2025-04-02) "anuláveis a requerimento do
filho, até um ano depois de atingir a maioridade … A anulação pode ser requerida depois de findar o
prazo se o filho … mostrar que só [teve] conhecimento do acto impugnado nos seis meses anteriores à
proposição da acção." Knowledge at `k`, filing at `t` (ages in months). -/
def adm1893 (k t : Nat) : Prop := t ≤ majority + 12 ∨ (k ≤ t ∧ t ≤ k + 6)

/-- Source: DL 47344/1966 [anexo] art. 1893 n.º 3 (vigor 2025-04-02) "no ano seguinte à prática dos
atos impugnados e antes de o menor atingir a maioridade". Act at `x`. -/
def adm1893n3 (x t : Nat) : Prop := x ≤ t ∧ t ≤ x + 12 ∧ t < majority

theorem n3_closes_before_child (x t : Nat) (h : adm1893n3 x t) : adm1893 0 t := by
  unfold adm1893n3 at h; unfold adm1893; omega

/-- **Finding**: no absolute limit for annulling the parents' acts … -/
theorem art1893_unbounded (T : Nat) : ∃ k t, T < t ∧ adm1893 k t :=
  ⟨T + 1, T + 1, by omega, Or.inr ⟨Nat.le_refl _, by omega⟩⟩

/-- … whereas the minor's own acts have a hard limit (125.º n.º 1 b)). Definitional restatement of
`adm125b` (the contrast lies in comparing it with `art1893_unbounded`). -/
theorem art125_bounded (t : Nat) (h : adm125b t) : t ≤ majority + 12 := h

/-- Source: DL 47344/1966 [anexo] art. 1916 n.º 2 (vigor 2008-11-30) "O levantamento pode ser pedido
… por qualquer dos pais, passado um ano sobre o trânsito em julgado da sentença de inibição ou da que
houver desatendido outro pedido de levantamento." Months since that decision. -/
def parentsMayRequest (t : Nat) : Prop := 12 ≤ t

/-- Source: DL 47344/1966 [anexo] art. 1981 n.º 3 c) (vigor 1900-01-01) "quando, passados 18 ou 6
meses, respetivamente, sobre o trânsito em julgado da sentença de inibição ou da que houver
desatendido outro pedido, o Ministério Público ou aqueles não tenham solicitado o levantamento".
`waitMonths sentence = true` → 18, rejection → 6. -/
def waitMonths (isInhibitionSentence : Bool) : Nat := if isInhibitionSentence then 18 else 6

/-- The parents' inaction is a real condition iff they could have asked within the waiting period. -/
theorem parent_inaction_meaningful_iff (w : Nat) :
    (∃ t, t < w ∧ parentsMayRequest t) ↔ 12 < w := by
  unfold parentsMayRequest
  constructor
  · rintro ⟨t, h1, h2⟩; omega
  · intro h; exact ⟨12, h, Nat.le_refl _⟩

/-- **Finding**: in the 6-month branch, the parents' inaction is automatically satisfied. -/
theorem rejection_branch_vacuous : ∀ t, t < waitMonths false → ¬ parentsMayRequest t := by
  intro t h; unfold waitMonths at h; unfold parentsMayRequest; simp at h; omega

theorem inhibition_branch_window :
    ∀ t, (t < waitMonths true ∧ parentsMayRequest t) ↔ (12 ≤ t ∧ t < 18) := by
  intro t; unfold waitMonths parentsMayRequest; simp; omega

/-! ## 7. Adoção (1980.º n.º 2, 1981.º n.º 1 a), 1991.º) -/

/-- Source: DL 47344/1966 [anexo] art. 1980 n.º 2 (vigor 2025-04-02) "O adotando deve ter menos de
18 anos à data do requerimento de adoção." -/
def adoptableAtRequest (r : Nat) : Prop := r < majority

/-- Source: DL 47344/1966 [anexo] art. 1981 n.º 1 a) (vigor 1900-01-01) "Do adoptando maior de doze
anos". -/
def consentNeeded (a : Nat) : Prop := 12 * 12 < a

/-- Source: DL 47344/1966 [anexo] art. 1991 n.º 1 c) (vigor 2025-04-02) "pelo adotado, até seis
meses a contar da data em que ele atingiu a maioridade." Filing at age `t`, decree at age `s`. -/
def revisionE (s t : Nat) : Prop := s ≤ t ∧ t ≤ majority + 6

theorem revision_e_void_iff (s : Nat) : (∃ t, revisionE s t) ↔ s ≤ majority + 6 := by
  unfold revisionE
  constructor
  · rintro ⟨t, h1, h2⟩; omega
  · intro h; exact ⟨s, Nat.le_refl _, h⟩

/-- **Finding**: the e) remedy can be extinguished before the decree exists, for an adoptee whose
consent was needed and who was a minor at the requerimento. -/
theorem revision_e_void_possible :
    ∃ r s, adoptableAtRequest r ∧ consentNeeded r ∧ r ≤ s ∧ ¬ ∃ t, revisionE s t := by
  refine ⟨215, 223, ?_, ?_, ?_, ?_⟩
  · unfold adoptableAtRequest majority; omega
  · unfold consentNeeded; omega
  · omega
  · rw [revision_e_void_iff]; unfold majority; omega

/-- Source: DL 47344/1966 [anexo] art. 1991 n.º 1 a)–b), n.º 2 (vigor 2025-04-02) "no prazo de seis
meses a contar da data em que tiveram conhecimento da adopção / dentro dos seis meses subsequentes à
cessação do vício … o pedido de revisão não poderá ser deduzido decorridos três anos sobre a data do
trânsito em julgado". `k` = knowledge / cessation, `tj` = trânsito. Modelling choice: the revision of a sentence can only be
requested after its trânsito em julgado (`tj ≤ t`); a vício that ceases long before the decree leaves
its 6-month window entirely before the trânsito. -/
def revisionAB (k tj t : Nat) : Prop := tj ≤ t ∧ k ≤ t ∧ t ≤ k + 6 ∧ t ≤ tj + 36

theorem revisionAB_open_iff (k tj : Nat) : (∃ t, revisionAB k tj t) ↔ (tj ≤ k + 6 ∧ k ≤ tj + 36) := by
  unfold revisionAB
  constructor
  · rintro ⟨t, h0, h1, h2, h3⟩; omega
  · intro h; exact ⟨max k tj, by omega, by omega, by omega, by omega⟩

/-! ## 8. Indignidade (2034.º–2036.º) — months since the opening of the succession -/

/-- Alternative reading. Source: DL 47344/1966 [anexo] art. 2036 n.º 1 (vigor 2015-01-29) "pode ser
intentada dentro do prazo de dois anos a contar da abertura da sucessão, ou dentro de um ano a
contar, quer da condenação pelos crimes que a determinam, quer do conhecimento das causas …
previstas nas alíneas c) e d) do artigo 2034.º". `cv` = conviction / knowledge. -/
def dl2036Alt (cv : Nat) : Nat := max 24 (cv + 12)

/-- Cumulative reading (same source). -/
def dl2036Cum (cv : Nat) : Nat := min 24 (cv + 12)

/-- Source: DL 47344/1966 [anexo] art. 2035 n.º 1 (vigor 1900-01-01) "A condenação … pode ser
posterior à abertura da sucessão". A declaration under 2034.º a)/b) can only be sought after the
conviction. -/
def actionPossible (dl : Nat → Nat) (cv : Nat) : Prop := ∃ t, cv ≤ t ∧ t ≤ dl cv

theorem cumulative2036_defeats_2035 (cv : Nat) (h : 24 < cv) : ¬ actionPossible dl2036Cum cv := by
  unfold actionPossible dl2036Cum; rintro ⟨t, h1, h2⟩; omega

theorem alt2036_12_months (cv t : Nat) (h1 : cv ≤ t) (h2 : t ≤ cv + 12) :
    t ≤ dl2036Alt cv := by
  unfold dl2036Alt; omega

/-- Source: DL 47344/1966 [anexo] art. 2308 n.º 2 (vigor 1900-01-01) "Sendo anulável o testamento ou
a disposição, a acção caduca ao fim de dois anos a contar da data em que o interessado teve
conhecimento do testamento e da causa da anulabilidade"; art. 2201 (vigor 1900-01-01) "É também
anulável a disposição testamentária determinada por erro, dolo ou coacção." -/
def dl2308Anul (k : Nat) : Nat := k + 24

/-- Source: DL 47344/1966 [anexo] art. 2308 n.º 1 (vigor 1900-01-01) "A acção de nulidade … caduca ao
fim de dez anos". -/
def dl2308Nul (k : Nat) : Nat := k + 120

/-- **Finding**: for 2034.º c) facts known after the opening, the annulment window always covers the
indignity window (same knowledge date `k` for both; 2308.º n.º 3 ignored). The second conjunct only
compares the two 2308.º periods; nullity is not the remedy for dolo. -/
theorem anulacao_outlasts_indignidade (k : Nat) : dl2036Alt k ≤ dl2308Anul k ∧ dl2308Anul k ≤ dl2308Nul k := by
  unfold dl2036Alt dl2308Anul dl2308Nul; omega

/-! ## 9. Testamento: capacidade, substituição pupilar e legítima -/

/-- Source: DL 47344/1966 [anexo] art. 2189 a) (vigor 2025-04-02) "São incapazes de testar: a) Os
menores"; art. 2191 (vigor 1900-01-01) "A capacidade do testador determina-se pela data do
testamento." Age at the date of the testament (months). -/
def canTest (ageAtTestament : Nat) : Prop := majority ≤ ageAtTestament

/-- Family left by the deceased: spouse?, number of children (stirpes), nearest ascendant degree
(0 = none, 1 = parents, 2 = further). -/
structure Fam where
  spouse : Bool
  desc : Nat
  ascDeg : Nat

/-- Legítima in sixths of the estate.
Source: DL 47344/1966 [anexo] art. 2158 (vigor 1978-04-01) "metade"; art. 2159 n.ºs 1–2 (vigor
1978-04-01) "dois terços … metade ou dois terços … conforme exista um só filho ou existam dois ou
mais"; art. 2161 n.ºs 1–2 (vigor 1978-04-01) "dois terços … metade ou de um terço"; art. 2157 (vigor
1978-04-01) order of the sucessão legítima. -/
def legitimaSixths (f : Fam) : Nat :=
  if 0 < f.desc then (if f.spouse then 4 else if f.desc = 1 then 3 else 4)
  else if 0 < f.ascDeg then (if f.spouse then 4 else if f.ascDeg = 1 then 3 else 2)
  else if f.spouse then 3 else 0

/-- Source: DL 47344/1966 [anexo] art. 2297 n.ºs 1–2 (vigor 1900-01-01) "para o caso de os mesmos
filhos falecerem antes de perfazer os dezoito anos … fica sem efeito logo que o substituído perfaça
os dezoito anos, ou se falecer deixando descendentes ou ascendentes"; art. 2300 (vigor 1900-01-01)
"só podem abranger os bens que o substituído haja adquirido por via do testador, embora a título de
legítima." -/
def pupilarEffective (ageAtDeath : Nat) (f : Fam) : Prop :=
  ageAtDeath < majority ∧ f.desc = 0 ∧ f.ascDeg = 0

/-- Source: DL 47344/1966 [anexo] art. 2298 n.ºs 1–2 (vigor 2019-02-10) "sem distinção de idade …
fica sem efeito logo que cesse a limitação referida ou se o substituído falecer deixando descendentes
ou ascendentes". -/
def quasePupilarEffective (f : Fam) : Prop := f.desc = 0 ∧ f.ascDeg = 0

/-- Hypothesis that the deceased's marriage (if any) respected the minimum age `minAge`.
Source: DL 47344/1966 [anexo] art. 1601 a) (vigor 2025-04-02) "A idade inferior a 18 anos" is a
dirimente impediment. This is an *assumption*, not a consequence of the law: a marriage contracted in
breach of it is only anulável (art. 1631 a), vigor 1997-04-01), has effects until annulled (art. 1632,
vigor 1900-01-01) and can be validated (art. 1633 n.º 1 a), vigor 2019-02-10); marriages at 16–17
celebrated before 2025-04-02 also subsist. -/
def marriageLawful (minAge : Nat) (ageAtDeath : Nat) (f : Fam) : Prop :=
  f.spouse = true → minAge ≤ ageAtDeath

/-- The pupilar period is exactly the testamentary incapacity period (2297.º vs 2189.º a)). -/
theorem pupilar_period_is_incapacity (a : Nat) (f : Fam) (h : pupilarEffective a f) : ¬ canTest a := by
  unfold pupilarEffective at h; unfold canTest; omega

/-- Converse: the age bounds coincide (`a < 18 years` ⇔ incapable of testing). -/
theorem pupilar_age_iff_incapacity (a : Nat) : a < majority ↔ ¬ canTest a := by
  unfold canTest; omega

/-- **Finding**: under the current 1601.º a), a pupilar substitution never affects any legítima. -/
theorem pupilar_no_legitima (a : Nat) (f : Fam) (h : pupilarEffective a f)
    (hm : marriageLawful majority a f) : legitimaSixths f = 0 := by
  unfold pupilarEffective at h; unfold marriageLawful at hm; unfold legitimaSixths
  obtain ⟨h1, h2, h3⟩ := h
  cases hs : f.spouse
  · simp [h2, h3]
  · have := hm hs; omega

/-- Under the pre-2025 minimum age of 16, a married minor's spouse had a 1/2 legítima. -/
theorem pupilar_old_law_conflict :
    ∃ a f, pupilarEffective a f ∧ marriageLawful (16 * 12) a f ∧ legitimaSixths f = 3 := by
  refine ⟨17 * 12, ⟨true, 0, 0⟩, ?_, ?_, ?_⟩
  · unfold pupilarEffective majority; simp
  · unfold marriageLawful; intro; omega
  · decide

/-- Under the current law, without the `marriageLawful` assumption: a minor whose (anulável, not yet
annulled — 1631.º a), 1632.º) marriage subsists leaves a spouse with a 1/2 legítima while the pupilar
substitution is effective. -/
theorem pupilar_annullable_marriage_conflict :
    ∃ a f, pupilarEffective a f ∧ ¬ marriageLawful majority a f ∧ legitimaSixths f = 3 := by
  refine ⟨17 * 12, ⟨true, 0, 0⟩, ?_, ?_, ?_⟩
  · unfold pupilarEffective majority; simp
  · unfold marriageLawful majority; simp
  · decide

/-- The quase-pupilar substitution can coexist with the spouse's 1/2 legítima. -/
theorem quasePupilar_spouse_legitima (f : Fam) (h : quasePupilarEffective f) :
    legitimaSixths f = if f.spouse then 3 else 0 := by
  unfold quasePupilarEffective at h; unfold legitimaSixths; simp [h.1, h.2]

/-! ## 10. Formas especiais: prazo de eficácia (2222.º) -/

/-- Restart reading ("por inteiro"). Source: DL 47344/1966 [anexo] art. 2222 n.ºs 1–2 (vigor
1900-01-01) "fica sem efeito decorridos dois meses sobre a cessação da causa … Se no decurso deste
prazo o testador for colocado de novo em circunstâncias impeditivas, o prazo é interrompido, devendo
começar a contar-se por inteiro a partir da cessação das novas circunstâncias." First cessation `c1`,
new impediment at `n` (`c1 ≤ n < c1 + 2`), new cessation `c2 ≥ n`. -/
def expiryRestart (c1 n c2 : Nat) : Nat := if n < c1 + 2 then c2 + 2 else c1 + 2

/-- Suspension reading (only the remaining time runs after `c2`). -/
def expirySuspend (c1 n c2 : Nat) : Nat := if n < c1 + 2 then c2 + (c1 + 2 - n) else c1 + 2

theorem restart2222_ge_suspend (c1 n c2 : Nat) (hn : c1 ≤ n) :
    expirySuspend c1 n c2 ≤ expiryRestart c1 n c2 ∧
    (n < c1 + 2 → (expirySuspend c1 n c2 < expiryRestart c1 n c2 ↔ c1 < n)) := by
  unfold expirySuspend expiryRestart; split <;> omega

/-! ## 11. Revogação tácita (2313.º) as a resolver per asset -/

structure Disp where
  date : Nat
  benef : Nat

def latest : List Disp → Nat
  | [] => 0
  | d :: l => max d.date (latest l)

/-- Source: DL 47344/1966 [anexo] art. 2313 n.ºs 1–2 (vigor 1900-01-01) "O testamento posterior que
não revogue expressamente o anterior revogá-lo-á apenas na parte em que for com ele incompatível. Se
aparecerem dois testamentos da mesma data … e implicarem contradição, haver-se-ão por não escritas em
ambos as disposições contraditórias." Dispositions of one asset; result = beneficiary or none.
Modelling choices: equal dates are treated as "não é possível determinar qual foi o posterior"; when
the latest same-date dispositions contradict each other the result is `none` — earlier dispositions
of the asset are *not* revived (a debatable reading of "haver-se-ão por não escritas"). -/
def resolve (l : List Disp) : Option Nat :=
  match l.filter (fun e => e.date == latest l) with
  | [] => none
  | d :: rest => if rest.all (fun e => e.benef == d.benef) then some d.benef else none

theorem latest_lt (l : List Disp) (x : Nat) (hx : 0 < x) (h : ∀ e ∈ l, e.date < x) : latest l < x := by
  induction l with
  | nil => simp [latest]; omega
  | cons d l ih =>
    have h1 := h d (by simp)
    have h2 := ih (fun e he => h e (by simp [he]))
    simp only [latest]; omega

theorem filter_none (l : List Disp) (x : Nat) (h : ∀ e ∈ l, e.date < x) :
    l.filter (fun e => e.date == x) = [] := by
  rw [List.filter_eq_nil_iff]; intro e he; have := h e he; simp; omega

/-- A strictly later disposition always prevails. -/
theorem later_wins (l : List Disp) (d : Disp) (h : ∀ e ∈ l, e.date < d.date) :
    resolve (d :: l) = some d.benef := by
  have hpos : 0 < d.date ∨ l = [] := by
    cases l with
    | nil => exact Or.inr rfl
    | cons e l' => exact Or.inl (by have := h e (by simp); omega)
  have hl : latest (d :: l) = d.date := by
    rcases hpos with hp | hp
    · have := latest_lt l d.date hp h; simp [latest]; omega
    · subst hp; simp [latest]
  unfold resolve; rw [hl]
  simp [filter_none l d.date h]

theorem latest_ge (l : List Disp) (e : Disp) (he : e ∈ l) : e.date ≤ latest l := by
  induction l with
  | nil => simp at he
  | cons d l ih =>
    simp [latest]; simp at he
    rcases he with he | he
    · subst he; omega
    · have := ih he; omega

/-- Strictly earlier dispositions never matter. -/
theorem earlier_irrelevant (l : List Disp) (d : Disp) (e0 : Disp) (he0 : e0 ∈ l)
    (h : ∀ e ∈ l, d.date < e.date) : resolve (d :: l) = resolve l := by
  have hge := latest_ge l e0 he0
  have h0 := h e0 he0
  have hl : latest (d :: l) = latest l := by simp [latest]; omega
  unfold resolve; rw [hl]
  have : (d.date == latest l) = false := by simp; omega
  simp [this]

/-- Two contradictory dispositions of the same date (and nothing later) cancel out. -/
theorem same_date_contradiction_void (l : List Disp) (d1 d2 : Disp) (hd : d1.date = d2.date)
    (hb : d1.benef ≠ d2.benef) (h : ∀ e ∈ l, e.date < d1.date) :
    resolve (d1 :: d2 :: l) = none := by
  have hpos : 0 < d1.date ∨ (d1.date = 0 ∧ l = []) := by
    cases l with
    | nil =>
      by_cases hz : d1.date = 0
      · exact Or.inr ⟨hz, rfl⟩
      · exact Or.inl (by omega)
    | cons e l' => exact Or.inl (by have := h e (by simp); omega)
  have hl : latest (d1 :: d2 :: l) = d1.date := by
    rcases hpos with hp | ⟨hp, hl⟩
    · have := latest_lt l d1.date hp h; simp [latest]; omega
    · subst hl; simp [latest]; omega
  unfold resolve; rw [hl]
  simp [hd, filter_none l d2.date (by rw [← hd]; exact h)]
  intro hc; exact hb hc.symm

/-! ## 12. Legados: rateio (2278.º) -/

/-- Pro-rata payment of legacies `ls` from an estate `H` (cents), floored.
Source: DL 47344/1966 [anexo] art. 2278 (vigor 1900-01-01) "Se os bens da herança não chegarem para
cobrir os legados, são estes pagos rateadamente". The exception for legados remuneratórios (treated
as debts of the estate) is not modelled: `ls` are the non-remuneratory legacies and `H` what is left. -/
def rateio (H : Nat) (ls : List Nat) : List Nat :=
  if ls.sum ≤ H then ls else ls.map (fun l => l * H / ls.sum)

theorem sum_map_div_mul (H L : Nat) (ls : List Nat) :
    (ls.map (fun l => l * H / L)).sum * L ≤ ls.sum * H := by
  induction ls with
  | nil => simp
  | cons a ls ih =>
    simp only [List.map_cons, List.sum_cons, Nat.add_mul]
    have := Nat.div_mul_le_self (a * H) L
    omega

theorem rateio_fits (H : Nat) (ls : List Nat) : (rateio H ls).sum ≤ H := by
  unfold rateio
  split
  · assumption
  · rename_i hlt
    have h1 := sum_map_div_mul H ls.sum ls
    have hpos : 0 < ls.sum := by omega
    have h2 : (ls.map (fun l => l * H / ls.sum)).sum * ls.sum ≤ H * ls.sum := by
      rw [Nat.mul_comm H]; exact h1
    exact Nat.le_of_mul_le_mul_right h2 hpos

theorem rateio_le_legacy (H : Nat) (ls : List Nat) (hlt : H < ls.sum) :
    ∀ l ∈ ls, l * H / ls.sum ≤ l := by
  intro l _
  apply Nat.div_le_of_le_mul
  rw [Nat.mul_comm ls.sum l]
  exact Nat.mul_le_mul_left l (by omega)

theorem rateio_mono (H H' L l : Nat) (h : H ≤ H') : l * H / L ≤ l * H' / L :=
  Nat.div_le_div_right (Nat.mul_le_mul_left l h)

end Law.Civil.Familia2
