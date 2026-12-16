import Law.Common
import Law.Justica.Magistrados

/-!
# Lei 68/2019 (Estatuto do Ministério Público): promotion to procurador-geral-adjunto, transfers,
# placement, appointment requirements for the MP offices, commissions of service, posse

## Articles formalized (ctx `decreto`)
148 (promotion competition to PGA: admission, number called and 1:2 proportion, jury, validity, audience),
152 (transfers: grounds, two-year lock in the listed places, exceptions, permutas),
153 (placement: first placement, ban on returning to juízos de competência genérica, ordering by classification
then seniority, re-inspection within two years, obligation to compete),
156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170 (requirements for each office:
category, merit classification, years of service, commission length and renewals, veto limits),
175 (PGR: six-year mandate, exoneration from previous office, reingresso, seniority),
178 (commissions of service: internal/external, conditions, five years of magistracy, cooling-off),
179 (default length and renewals of commissions, vacancies, time counted as effective service),
180 (cessation: 60 days' notice, tacit approval after 30 days, internal cessation with prior hearing),
181 (posse: 10 days from the day after publication, extension), 183 (failure to take posse).

## Modelling choices and readings
* "classificação de mérito" = Muito Bom or Bom com distinção, read from art. 139 n.º 2 (defined locally,
  `merito`). The classification type is `Classif` from `Law.Justica.Magistrados`.
* Years of service, commission lengths and the PGR mandate are whole years (ℕ); the art. 152 lock is in
  months; posse, cessation and justification deadlines in days (day numbers, e.g. `Date.toDays`).
* Commissions are `Comissao` records (length, maximum number of renewals or `none` = unlimited).
  Arts. 160 n.º 5, 164 n.º 4, 165 n.º 4 and 169 n.º 2 give renewals but no length: the length is the
  art. 179 n.º 1 default ("Na falta de disposição especial … três anos"). Art. 168 states no commission at all;
  no commission is modelled for it.
* Art. 159 n.º 1: "que exerçam funções na comarca" is read as applying to both PGAs and PRs (one `Bool`).
* Art. 162 n.º 2: the exceptional third term requires that no other candidate exists for the comarca (`Bool`).
* Art. 179 n.º 2–3: external commissions and internal ones under art. 95 n.º 2 b)–f) renew once; with
  "excecional interesse público" (`Bool`) one more renewal of at most three years. Art. 95 n.º 2 a)
  (international courts / cooperation) lasts as long as the activity (input) and is renewable.
* Art. 180 n.º 1 a): "antecedência mínima de 60 dias" = filed ≤ desired − 60; tacit approval on day
  filing + 30 when no refusal has been issued.
* Art. 181 n.º 2: the 10 days start "no dia imediato ao da publicação": last day = publication + 10.
* Judgment calls are `Bool` inputs (necessidades gerais de serviço, casos justificados, interesse público,
  incumprimento de objetivos, compatibility and connection with justice, direitos de terceiros).
* Art. 148 n.º 2 selection by seniority is modelled as taking the most senior candidates from each
  classification list (lists given already sorted by seniority, renouncing candidates removed).

## Notes (not findings)
* Art. 153 n.º 3 opens with "Sem prejuízo do estatuído no n.º 5", but n.º 5 concerns re-inspection after
  loss of placement requirements and does not qualify the ban of n.º 3; the remission is inert.
* Art. 162 n.º 1 says "Muito Bom ou Bom com distinção" where the neighbouring articles say "classificação de
  mérito"; by art. 139 n.º 2 these are the same (`coord162_class_eq_merito`).
* Art. 148 n.º 1 ("classificação de mérito") and n.º 2 ("Muito Bom ou Bom com distinção") also coincide.

## Theorems
* `split148_exists_iff` (FINDING): calling exactly 2n candidates in the proportion "um Bom com distinção para
  cada dois Muito Bom" is possible iff n (places) is a multiple of 3; no rounding rule is given.
* `service_ladder`: the PR service thresholds 3 < 10 < 15 < 25 years nest: eligibility for the 25-year offices
  (165 n.º 2, 166–168 n.º 1) implies eligibility for the 15-year offices (159, 162, 164 n.º 2, 165 n.º 3),
  which implies the 10-year ones (157, 158, 160 n.º 2, 168 n.º 2), which implies the quadros complementares (156,
  ignoring merit).
* `inspetor_imp_dciap`, `inspetor_strict`: the inspector requirement (Muito Bom, 15 years) is strictly
  stronger than the DCIAP staff requirement (mérito, 15 years) — they differ exactly for Bom com distinção.
* `special_max_nine`: every office with "três anos, renovável por duas vezes" (or the default length with
  two renewals) caps at 9 years; `coord162_max`: the comarca coordinator caps at 6 years, 9 only when no other
  candidate exists; `externa179_max`: external commissions cap at 6 years, 9 with exceptional public interest;
  `vogal170_unbounded`: the Conselho Consultivo commission has no cap.
* `transfer152_after_lock`, `transfer152_mono`: after 24 months the lock never bars a requested transfer, and
  permission is monotone in time.
* `colocacao153_class_first`: a strictly better classification always precedes, whatever the seniority.
* `vogais170_min`: the two-thirds floor is m ≥ ⌈2N/3⌉.
* `tacit180_before_desired`: a validly filed cessation request is tacitly approved at least 30 days before the
  desired cessation date.
* `cooling178_mono`: the cooling-off condition of art. 178 n.º 5 is monotone in time back in the MP.

## Left out
Curricular evaluation weights (148 n.º 5, left to the jury and regulation), the content of Lei 4/85 art. 29
(175 n.º 5) and CRP art. 133 m) (175 n.º 2), CSMP regulations, preference factors without an order beyond the
one stated.
-/

namespace Law.Acts.Lei_68_2019.P020

open Law.Justica.Magistrados (Classif)

/-- Categories of MP magistrates relevant here. -/
inductive Cat | pga | pr
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 139 n.º 2 (vigor 1900-01-01). Muito Bom and Bom com distinção are
"classificações de mérito". -/
def merito : Classif → Bool
  | .muitoBom | .bomDistincao => true
  | _ => false

/-- A magistrate as seen by the appointment rules. -/
structure Mag where
  cat : Cat
  classif : Classif
  anos : Nat          -- years of service
  deriving Repr

/-- PR with merit classification and at least `n` years of service (the recurring PR clause). -/
def prMerito (n : Nat) (m : Mag) : Bool := m.cat == .pr && merito m.classif && decide (n ≤ m.anos)

/-- PGA, or PR with merit and at least `n` years ("de entre procuradores-gerais-adjuntos ou procuradores da
República, estes com classificação de mérito e pelo menos n anos de serviço"). -/
def pgaOuPrMerito (n : Nat) (m : Mag) : Bool := m.cat == .pga || prMerito n m

/-! ## Commissions of service -/

/-- A commission: length in years and the maximum number of renewals (`none` = unlimited). -/
structure Comissao where
  dur : Nat
  maxRenov : Option Nat
  deriving Repr, DecidableEq

/-- Maximum total tenure in years (`none` when renewals are unlimited). -/
def Comissao.maxTotal (c : Comissao) : Option Nat := c.maxRenov.map (fun r => c.dur * (r + 1))

/-- Whether a further renewal is allowed after `feitas` renewals. -/
def Comissao.renovavel (c : Comissao) (feitas : Nat) : Bool :=
  match c.maxRenov with
  | none => true
  | some r => decide (feitas < r)

/-- Source: Lei 68/2019 [decreto] art. 179 n.º 1 (vigor 1900-01-01). Default commission: three years, renewable
(no limit). -/
def comissaoDefault : Comissao := ⟨3, none⟩

/-! ## Art. 148 — promotion to procurador-geral-adjunto -/

/-- Source: Lei 68/2019 [decreto] art. 148 n.º 1 (vigor 1900-01-01). Admission to the competition: procuradores da
República with merit classification. -/
def admissivel148 (m : Mag) : Bool := m.cat == .pr && merito m.classif

/-- Source: Lei 68/2019 [decreto] art. 148 n.º 2 (vigor 1900-01-01). Number called: twice the places put to
competition. -/
def chamados148 (lugares : Nat) : Nat := 2 * lugares

/-- Source: Lei 68/2019 [decreto] art. 148 n.º 2 (vigor 1900-01-01). An exact call: `bd` Bom com distinção and `mb`
Muito Bom, totalling twice the places, one BD for every two MB. -/
def splitExato148 (lugares bd mb : Nat) : Prop := bd + mb = chamados148 lugares ∧ mb = 2 * bd

/-- Source: Lei 68/2019 [decreto] art. 148 n.º 2 (vigor 1900-01-01). Called candidates: the `nBD` most senior Bom
com distinção and the `nMB` most senior Muito Bom among those who have not renounced (lists sorted by seniority
in the category, descending). The quotas are inputs because the statute gives no rounding rule. -/
def chamar148 {α : Type} (bdPorAntiguidade mbPorAntiguidade : List (α × Bool)) (nBD nMB : Nat) : List α :=
  let naoRenuncia (l : List (α × Bool)) := (l.filter (fun p => !p.2)).map Prod.fst
  (naoRenuncia bdPorAntiguidade).take nBD ++ (naoRenuncia mbPorAntiguidade).take nMB

/-- Source: Lei 68/2019 [decreto] art. 148 n.º 6 (vigor 1900-01-01). Jury: the PGR (or delegate) as president,
two PGAs with at least five years in the category and two jurists of recognised merit. -/
def juri148Valido (anosCategoriaPGAs : List Nat) (juristas : Nat) : Bool :=
  anosCategoriaPGAs.length == 2 && anosCategoriaPGAs.all (fun a => decide (5 ≤ a)) && juristas == 2

/-- Source: Lei 68/2019 [decreto] art. 148 n.º 8 (vigor 1900-01-01). The graduation is valid for a period fixed by
the CSMP between one and three years, for vacancies arising in that period (years from the graduation). -/
def validade148Ok (periodo : Nat) : Bool := decide (1 ≤ periodo) && decide (periodo ≤ 3)

def graduacaoAplicavel148 (periodo anoVaga : Nat) : Bool := validade148Ok periodo && decide (anoVaga < periodo)

/-- Source: Lei 68/2019 [decreto] art. 148 n.º 9 (vigor 1900-01-01). Audiência prévia on the provisional list: not
less than 10 days. -/
def audiencia148Ok (dias : Nat) : Bool := decide (10 ≤ dias)

/-- FINDING: an exact call in the 1:2 proportion exists iff the number of places is a multiple of 3. -/
theorem split148_exists_iff (n : Nat) : (∃ bd mb, splitExato148 n bd mb) ↔ n % 3 = 0 := by
  unfold splitExato148 chamados148
  constructor
  · intro ⟨bd, mb, h1, h2⟩; omega
  · intro h; exact ⟨2 * (n / 3), 4 * (n / 3), by omega, by omega⟩

/-- E.g. one place: two called, which cannot be one BD per two MB. -/
theorem split148_one_place : ¬ ∃ bd mb, splitExato148 1 bd mb := by
  rw [split148_exists_iff]; decide

/-! ## Art. 152 — transfers and permutas -/

inductive Fundamento152 | pedido | disciplinar
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 152 n.ºs 2–4 (vigor 1900-01-01). Situation of the magistrate. -/
structure Situacao152 where
  lugarRestrito : Bool        -- efetivo in DIAP, juízos centrais, TCTA, TAC, TT or TAF
  movimentacaoObrigatoria : Bool  -- n.º 4: then the placement was not "a pedido"
  novoLugar : Bool            -- provimento em novos lugares
  deliberacaoCSMP : Bool      -- necessidades gerais de serviço
  deriving Repr

/-- Source: Lei 68/2019 [decreto] art. 152 n.ºs 1–4 (vigor 1900-01-01). A transfer happens on request or by
disciplinary decision; a requested transfer from a listed place is allowed only 24 months after nomination,
unless the placement was not on request (compulsory movement), a new place was filled, or the CSMP so decides. -/
def podeTransferir152 (f : Fundamento152) (s : Situacao152) (mesesDesdeNomeacao : Nat) : Bool :=
  match f with
  | .disciplinar => true
  | .pedido => !s.lugarRestrito || s.movimentacaoObrigatoria || s.novoLugar || s.deliberacaoCSMP
      || decide (24 ≤ mesesDesdeNomeacao)

/-- Source: Lei 68/2019 [decreto] art. 152 n.º 5 (vigor 1900-01-01). Permutas are allowed without prejudice to
third parties' rights. -/
def permuta152 (prejudicaTerceiros : Bool) : Bool := !prejudicaTerceiros

theorem transfer152_after_lock (f : Fundamento152) (s : Situacao152) (t : Nat) (h : 24 ≤ t) :
    podeTransferir152 f s t = true := by
  cases f <;> simp [podeTransferir152, h]

theorem transfer152_mono (f : Fundamento152) (s : Situacao152) (t u : Nat) (htu : t ≤ u)
    (h : podeTransferir152 f s t = true) : podeTransferir152 f s u = true := by
  cases f with
  | disciplinar => rfl
  | pedido =>
    simp only [podeTransferir152, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
    rcases h with h | h
    · exact Or.inl h
    · exact Or.inr (by omega)

/-! ## Art. 153 — placement -/

/-- Source: Lei 68/2019 [decreto] art. 153 n.º 2 (vigor 1900-01-01). A PR cannot refuse the first placement after
serving in juízos locais de competência genérica. -/
def podeRecusar153 (primeiraAposGenerica : Bool) : Bool := !primeiraAposGenerica

/-- Source: Lei 68/2019 [decreto] art. 153 n.º 3 (vigor 1900-01-01). A PR with more than five years of effective
service already in specialised courts cannot request a juízo local de competência genérica. -/
def podeRequererGenerica153 (anosEfetivos : Nat) (emEspecializado : Bool) : Bool :=
  !(decide (5 < anosEfetivos) && emEspecializado)

/-- Rank of a classification (higher = better). -/
def classRank : Classif → Nat
  | .muitoBom => 4 | .bomDistincao => 3 | .bom => 2 | .suficiente => 1 | .mediocre => 0

/-- Source: Lei 68/2019 [decreto] art. 153 n.º 4 (vigor 1900-01-01). General criteria, in decreasing order:
classification, then seniority. `precede a b` = a goes before b. -/
def precede153 (a b : Classif × Nat) : Bool :=
  decide (classRank b.1 < classRank a.1) || (classRank a.1 == classRank b.1 && decide (b.2 < a.2))

/-- Source: Lei 68/2019 [decreto] art. 153 n.ºs 5–6 (vigor 1900-01-01). A PR who lost the placement requirements
is re-inspected within two years of the classification; if the new inspection again determines the loss, the
magistrate must compete in the next movement. -/
def reinspecaoNoPrazo153 (anoClassif anoNovaInspecao : Nat) : Bool := decide (anoNovaInspecao ≤ anoClassif + 2)

def obrigadoConcorrer153 (perdeuRequisitos novaInspecaoConfirma : Bool) : Bool :=
  perdeuRequisitos && novaInspecaoConfirma

theorem colocacao153_class_first (ca cb : Classif) (aa ab : Nat) (h : classRank cb < classRank ca) :
    precede153 (ca, aa) (cb, ab) = true ∧ precede153 (cb, ab) (ca, aa) = false := by
  simp [precede153, h]; omega

/-! ## Arts. 156–158 — quadros complementares, specialised courts, heads of procuradoria / DIAP sections -/

/-- Source: Lei 68/2019 [decreto] art. 156 n.º 1 (vigor 1900-01-01). Quadros complementares: PR with at least three
years of service (valid until the next movement; all places go to the annual movement, n.º 2). -/
def elegivel156 (m : Mag) : Bool := m.cat == .pr && decide (3 ≤ m.anos)

/-- Source: Lei 68/2019 [decreto] art. 157 n.º 1 (vigor 1900-01-01). Juízos centrais, instrução criminal, família e
menores, trabalho, comércio, execução, TCTA, TAC, TT, TAF: PR with merit and at least 10 years. -/
def elegivel157 (m : Mag) : Bool := prMerito 10 m

/-- Source: Lei 68/2019 [decreto] art. 157 n.ºs 2–4 (vigor 1900-01-01). Preference, in decreasing order:
curriculum (classifications), experience in the area, specific training (CEJ courses). Lexicographic. -/
def prefere157 (a b : Nat × Nat × Nat) : Bool :=
  decide (b.1 < a.1) || (a.1 == b.1 && (decide (b.2.1 < a.2.1) || (a.2.1 == b.2.1 && decide (b.2.2 < a.2.2))))

/-- Source: Lei 68/2019 [decreto] art. 157 n.º 5 (vigor 1900-01-01). Complementary training may be imposed only on
those placed without prior experience or specific training. -/
def formacaoComplementarPossivel157 (experiencia formacao : Bool) : Bool := !experiencia || !formacao

/-- Source: Lei 68/2019 [decreto] art. 158 n.º 1 (vigor 1900-01-01). Procurador dirigente de procuradoria and of
DIAP section: PR with merit and at least 10 years. -/
def elegivel158 (m : Mag) : Bool := prMerito 10 m

/-- Source: Lei 68/2019 [decreto] art. 158 n.º 2 (vigor 1900-01-01). Preference: curriculum, then experience. -/
def prefere158 (a b : Nat × Nat) : Bool :=
  decide (b.1 < a.1) || (a.1 == b.1 && decide (b.2 < a.2))

/-! ## Arts. 159–169 — directors and other offices -/

/-- Source: Lei 68/2019 [decreto] art. 159 n.º 1 (vigor 2025-07-25). Director of the DIAP: PGA or PR (merit, 15
years) serving in the comarca. -/
def elegivel159 (m : Mag) (naComarca : Bool) : Bool := naComarca && pgaOuPrMerito 15 m

/-- Source: Lei 68/2019 [decreto] art. 159 n.º 2 (vigor 2025-07-25). Three years, renewable twice. -/
def comissao159 : Comissao := ⟨3, some 2⟩

/-- Source: Lei 68/2019 [decreto] art. 160 n.ºs 1–3 (vigor 1900-01-01). DIAP regionais: director a PGA; section
heads PGA or PR (merit, 10 years); PR places: PR with merit. -/
def elegivel160Diretor (m : Mag) : Bool := m.cat == .pga
def elegivel160Seccao (m : Mag) : Bool := pgaOuPrMerito 10 m
def elegivel160PR (m : Mag) : Bool := m.cat == .pr && merito m.classif

/-- Source: Lei 68/2019 [decreto] art. 160 n.º 5 (vigor 1900-01-01). Renewable commission, the director's twice;
length from art. 179 n.º 1. -/
def comissao160Diretor : Comissao := ⟨comissaoDefault.dur, some 2⟩
def comissao160Outros : Comissao := comissaoDefault

/-- Source: Lei 68/2019 [decreto] art. 161 n.ºs 1, 3 (vigor 1900-01-01). Coordinator of the administrative and tax
procuradorias: a PGA serving in the Tribunal Central Administrativo; three years, renewable twice. -/
def elegivel161 (m : Mag) (noTCA : Bool) : Bool := m.cat == .pga && noTCA
def comissao161 : Comissao := ⟨3, some 2⟩

/-- Source: Lei 68/2019 [decreto] art. 162 n.º 1 (vigor 2025-07-25). Comarca coordinator: effective PGA, or effective
PR with at least 15 years and Muito Bom or Bom com distinção. -/
def elegivel162 (m : Mag) (efetivo : Bool) : Bool :=
  efetivo && (m.cat == .pga ||
    (m.cat == .pr && decide (15 ≤ m.anos) && (m.classif == .muitoBom || m.classif == .bomDistincao)))

/-- Source: Lei 68/2019 [decreto] art. 162 n.º 2 (vigor 2025-07-25). Three years, renewable once, exceptionally once
more if there is no other candidate for the comarca. -/
def comissao162 (semOutroCandidato : Bool) : Comissao := ⟨3, some (if semOutroCandidato then 2 else 1)⟩

/-- Source: Lei 68/2019 [decreto] art. 163 n.ºs 2–3 (vigor 1900-01-01). PGA places in the Relação and TCA: PGAs by
competition; the coordinator of a Relação outside the regional seat serves three years, renewable twice. -/
def elegivel163 (m : Mag) : Bool := m.cat == .pga
def comissao163 : Comissao := ⟨3, some 2⟩

/-- Source: Lei 68/2019 [decreto] art. 164 n.ºs 1–2, 165 n.º 1 (vigor 1900-01-01). The CSMP cannot veto more than
two of the names proposed by the PGR (also art. 170 n.º 3, per vacancy). -/
def vetoOk (vetados : Nat) : Bool := decide (vetados ≤ 2)

/-- Source: Lei 68/2019 [decreto] art. 164 n.ºs 1–2, 4 (vigor 1900-01-01). DCIAP: director a PGA; staff PGA or PR
(merit, 15 years); director's commission renewable twice, staff renewable (length from art. 179 n.º 1). -/
def elegivel164Diretor (m : Mag) : Bool := m.cat == .pga
def elegivel164 (m : Mag) : Bool := pgaOuPrMerito 15 m
def comissao164Diretor : Comissao := ⟨comissaoDefault.dur, some 2⟩

/-- Source: Lei 68/2019 [decreto] art. 165 n.ºs 1–4 (vigor 1900-01-01). Departamento de contencioso do Estado:
director a PGA or a PR with merit and 25 years; staff PGA or PR (merit, 15 years); director renewable twice. -/
def elegivel165Diretor (m : Mag) : Bool := pgaOuPrMerito 25 m
def elegivel165 (m : Mag) : Bool := pgaOuPrMerito 15 m
def comissao165Diretor : Comissao := ⟨comissaoDefault.dur, some 2⟩

/-- Source: Lei 68/2019 [decreto] art. 166 n.ºs 1–2 (vigor 1900-01-01). Director of IT: PGA or PR (merit, 25 years);
three years, renewable twice. -/
def elegivel166 (m : Mag) : Bool := pgaOuPrMerito 25 m
def comissao166 : Comissao := ⟨3, some 2⟩

/-- Source: Lei 68/2019 [decreto] art. 167 n.ºs 1–2 (vigor 1900-01-01). Director of judicial cooperation: PGA or PR
(merit, 25 years); three years, renewable twice. -/
def elegivel167 (m : Mag) : Bool := pgaOuPrMerito 25 m
def comissao167 : Comissao := ⟨3, some 2⟩

/-- Source: Lei 68/2019 [decreto] art. 168 n.ºs 1–2 (vigor 1900-01-01). Gabinetes de coordenação nacional: director
PGA or PR (merit, 25 years); staff PR with merit and at least 10 years. -/
def elegivel168Diretor (m : Mag) : Bool := pgaOuPrMerito 25 m
def elegivel168 (m : Mag) : Bool := prMerito 10 m

/-- Source: Lei 68/2019 [decreto] art. 169 n.ºs 1–2 (vigor 1900-01-01). Inspectors: PGA, or PR with Muito Bom and at
least 15 years; commission renewable twice (length from art. 179 n.º 1); paid as PGA (n.º 3). -/
def elegivel169 (m : Mag) : Bool :=
  m.cat == .pga || (m.cat == .pr && m.classif == .muitoBom && decide (15 ≤ m.anos))
def comissao169 : Comissao := ⟨comissaoDefault.dur, some 2⟩

/-! ## Art. 170 — vogais of the Conselho Consultivo -/

inductive Vogal | mp | judicial | jurista
  deriving DecidableEq, Repr

structure Candidato170 where
  tipo : Vogal
  meritoCientifico : Bool       -- n.º 2 a)
  anosAtividade : Nat
  sujeitoClassificacao : Bool   -- "tratando-se de magistrados que devam ser classificados"
  classif : Classif
  idoneidade : Bool             -- n.º 2 c)
  idade : Nat
  deriving Repr

/-- Source: Lei 68/2019 [decreto] art. 170 n.º 2 (vigor 1900-01-01). Conditions: scientific merit for all;
magistrates 15 years in either magistracy and Muito Bom if classifiable; other jurists civic integrity, 15 years
of legal practice and age not above 70. -/
def elegivel170 (c : Candidato170) : Bool :=
  c.meritoCientifico && decide (15 ≤ c.anosAtividade) &&
  match c.tipo with
  | .mp | .judicial => !c.sujeitoClassificacao || c.classif == .muitoBom
  | .jurista => c.idoneidade && decide (c.idade ≤ 70)

/-- Source: Lei 68/2019 [decreto] art. 170 n.º 1 (vigor 1900-01-01). MP vogais not fewer than two thirds of all. -/
def composicao170Ok (vogaisMP total : Nat) : Bool := decide (vogaisMP ≤ total) && decide (2 * total ≤ 3 * vogaisMP)

/-- Source: Lei 68/2019 [decreto] art. 170 n.º 4 (vigor 1900-01-01). Judicial magistrates, PRs and jurists are paid
as PGA. -/
def remuneracaoPGA170 (tipo : Vogal) (cat : Option Cat) : Bool :=
  match tipo with
  | .mp => cat == some .pr || cat == some .pga
  | _ => true

/-- Source: Lei 68/2019 [decreto] art. 170 n.º 5 (vigor 1900-01-01). Three years, renewable (no limit). -/
def comissao170 : Comissao := ⟨3, none⟩

theorem vogais170_min (m n : Nat) (h : m ≤ n) : composicao170Ok m n = true ↔ (2 * n + 2) / 3 ≤ m := by
  simp [composicao170Ok, h]; omega

/-! ## Art. 175 — Procurador-Geral da República -/

inductive Origem175 | magistradoJudicial | magistradoMP | trabalhadorPublico | outro
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 175 n.º 2 (vigor 1900-01-01). Six-year mandate (subject to exoneration by
the President under the Constitution, an input). -/
def mandato175 : Nat := 6

def fimMandato175 (inicio : Nat) (exoneracao : Option Nat) : Nat :=
  match exoneracao with
  | some e => min e (inicio + mandato175)
  | none => inicio + mandato175

/-- Source: Lei 68/2019 [decreto] art. 175 n.ºs 3–4 (vigor 1900-01-01). Appointment entails exoneration from the
previous office, and the right to return without loss of seniority, for magistrates and public employees. -/
def exoneraAnterior175 (o : Origem175) : Bool := o != .outro
def reingresso175 (o : Origem175) : Bool := o != .outro

/-- Source: Lei 68/2019 [decreto] art. 175 n.º 6 (vigor 1900-01-01). For a magistrate, time as PGR counts in full
as service in the magistracy. -/
def antiguidadeApos175 (o : Origem175) (antes anosPGR : Nat) : Nat :=
  match o with
  | .magistradoJudicial | .magistradoMP => antes + anosPGR
  | _ => antes

/-! ## Arts. 178–180 — commissions of service -/

/-- Source: Lei 68/2019 [decreto] art. 178 n.ºs 3–4 (vigor 1900-01-01). Authorisation: at least five years of
magistracy (all commissions); for external ones, compatibility with the category and either a strong connection
with justice / MP areas or particular public relevance. -/
def autoriza178 (externa : Bool) (anosMagistratura : Nat) (compativel conexao relevante : Bool) : Bool :=
  decide (5 ≤ anosMagistratura) && (!externa || (compativel && (conexao || relevante)))

/-- Source: Lei 68/2019 [decreto] art. 178 n.º 5 (vigor 1900-01-01). A new external commission after a previous one
requires at least as long back in the MP as the previous commission lasted, unless relevant public interest. -/
def cooling178 (anteriorExterna : Option Nat) (anosRegresso : Nat) (interessePublico : Bool) : Bool :=
  match anteriorExterna with
  | none => true
  | some d => interessePublico || decide (d ≤ anosRegresso)

theorem cooling178_mono (a : Option Nat) (t u : Nat) (i : Bool) (htu : t ≤ u)
    (h : cooling178 a t i = true) : cooling178 a u i = true := by
  cases a with
  | none => rfl
  | some d =>
    simp only [cooling178, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
    rcases h with h | h
    · exact Or.inl h
    · exact Or.inr (by omega)

/-- Kinds of commission for art. 179. -/
inductive Funcao179 | externa | equiparadaA | equiparadaBF | propriaMP
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 179 n.ºs 1–4 (vigor 1900-01-01). Length and renewals absent a special rule:
three years, renewable; external and art. 95 n.º 2 b)–f) commissions renew once (a second renewal of up to three
years with exceptional public interest); art. 95 n.º 2 a) lasts as long as the activity, renewable. -/
def comissao179 (f : Funcao179) (atividade : Nat) (excecional : Bool) : Comissao :=
  match f with
  | .externa | .equiparadaBF => ⟨3, some (if excecional then 2 else 1)⟩
  | .equiparadaA => ⟨atividade, none⟩
  | .propriaMP => comissaoDefault

/-- Source: Lei 68/2019 [decreto] art. 179 n.ºs 5–6 (vigor 1900-01-01). Vacancy at the place of origin: internal
commissions at first instance do not open one; external ones do, save special legislation. `none` = not settled
by the article (internal commissions above first instance). -/
def abreVaga179 (externa primeiraInstancia legislacaoEspecial : Bool) : Option Bool :=
  if externa then some (!legislacaoEspecial)
  else if primeiraInstancia then some false else none

/-- Source: Lei 68/2019 [decreto] art. 180 n.º 1 a) (vigor 1900-01-01). Request with at least 60 days' notice;
deemed granted if not refused within 30 days of filing. Days are day numbers. -/
def pedidoTempestivo180 (entrada pretendida : Nat) : Bool := decide (entrada + 60 ≤ pretendida)
def deferidoTacito180 (entrada : Nat) (indeferimento : Option Nat) (hoje : Nat) : Bool :=
  decide (entrada + 30 ≤ hoje) &&
    match indeferimento with
    | none => true
    | some d => decide (entrada + 30 < d)

/-- Source: Lei 68/2019 [decreto] art. 180 n.ºs 1 b)–c), 2 (vigor 1900-01-01). Other grounds: external commission
ends on placement as auxiliary at the magistrate's request; internal one by reasoned CSMP decision for failure to
meet objectives or inadequacy, after hearing the magistrate. -/
def cessa180 (externa colocacaoAuxiliarPedida incumprimento audicaoPrevia : Bool) : Bool :=
  (externa && colocacaoAuxiliarPedida) || (!externa && incumprimento && audicaoPrevia)

theorem tacit180_before_desired (e p : Nat) (h : pedidoTempestivo180 e p = true) :
    deferidoTacito180 e none (e + 30) = true ∧ e + 30 + 30 ≤ p := by
  simp [pedidoTempestivo180, deferidoTacito180] at *; omega

/-! ## Arts. 181, 183 — posse -/

/-- Source: Lei 68/2019 [decreto] art. 181 n.ºs 2–3 (vigor 1900-01-01). Absent a special period, 10 days counted
from the day after publication in the Diário da República; the CSMP may extend it in justified cases. -/
def ultimoDiaPosse181 (publicacao : Nat) (prazoEspecial : Option Nat) (prorrogacao : Nat) : Nat :=
  publicacao + prazoEspecial.getD 10 + prorrogacao

def posseTempestiva181 (publicacao dia : Nat) (prazoEspecial : Option Nat) (prorrogacao : Nat) : Bool :=
  decide (publicacao < dia) && decide (dia ≤ ultimoDiaPosse181 publicacao prazoEspecial prorrogacao)

/-- Outcome of an unjustified failure to take posse. -/
structure EfeitoFalta183 where
  abandono : Bool
  anulaNomeacao : Bool
  inabilitacaoAnos : Nat
  deriving Repr, DecidableEq

/-- Source: Lei 68/2019 [decreto] art. 183 n.ºs 1–2 (vigor 1900-01-01). Unjustified failure is equivalent to
abandonment; on a first nomination it annuls the nomination and bars the same office for two years. -/
def efeitoFalta183 (justificada primeiraNomeacao : Bool) : EfeitoFalta183 :=
  if justificada then ⟨false, false, 0⟩
  else if primeiraNomeacao then ⟨true, true, 2⟩ else ⟨true, false, 0⟩

/-- Source: Lei 68/2019 [decreto] art. 183 n.º 3 (vigor 1900-01-01). The justification must be requested within
eight days of the end of the justifying cause. -/
def justificacaoTempestiva183 (cessacaoCausa pedido : Nat) : Bool := decide (pedido ≤ cessacaoCausa + 8)

/-! ## Theorems across the offices -/

/-- The service thresholds nest (for PRs). -/
theorem service_ladder (m : Mag) :
    (elegivel166 m = true → elegivel164 m = true) ∧
    (elegivel164 m = true → elegivel160Seccao m = true) ∧
    (elegivel157 m = true → elegivel156 m = true) ∧
    (elegivel157 m = true → elegivel168 m = true) := by
  cases m with
  | mk c k a =>
    cases c <;> cases k <;>
      simp [elegivel166, elegivel164, elegivel160Seccao, elegivel157, elegivel156, elegivel168,
        pgaOuPrMerito, prMerito, merito] <;> omega

/-- The comarca-coordinator classification clause is exactly "classificação de mérito". -/
theorem coord162_class_eq_merito (m : Mag) (e : Bool) :
    elegivel162 m e = (e && pgaOuPrMerito 15 m) := by
  cases m with
  | mk c k a => cases c <;> cases k <;> cases e <;> simp [elegivel162, pgaOuPrMerito, prMerito, merito, Bool.and_comm]

theorem inspetor_imp_dciap (m : Mag) (h : elegivel169 m = true) : elegivel164 m = true := by
  cases m with
  | mk c k a => cases c <;> cases k <;> simp_all [elegivel169, elegivel164, pgaOuPrMerito, prMerito, merito]

/-- They differ exactly on PRs with Bom com distinção and ≥ 15 years. -/
theorem inspetor_strict :
    elegivel164 ⟨.pr, .bomDistincao, 15⟩ = true ∧ elegivel169 ⟨.pr, .bomDistincao, 15⟩ = false := by decide

theorem special_max_nine :
    [comissao159, comissao160Diretor, comissao161, comissao163, comissao164Diretor, comissao165Diretor,
      comissao166, comissao167, comissao169].all (fun c => c.maxTotal == some 9) = true := by decide

theorem coord162_max (s : Bool) :
    (comissao162 s).maxTotal = some (if s then 9 else 6) := by cases s <;> rfl

theorem externa179_max (a : Nat) (e : Bool) :
    (comissao179 .externa a e).maxTotal = some (if e then 9 else 6) := by cases e <;> rfl

theorem vogal170_unbounded (k : Nat) : comissao170.renovavel k = true ∧ comissao170.maxTotal = none := ⟨rfl, rfl⟩

end Law.Acts.Lei_68_2019.P020
