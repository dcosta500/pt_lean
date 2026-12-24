import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Auxiliares
import Law.Prazos.Counting

/-!
# Código Civil (DL 47344/1966 [anexo]), batch 005: filiation, parental responsibilities, tutelage, adoption

## Articles formalized
1805, 1809, 1841, 1843, 1844, 1845, 1857, 1866, 1876, 1886, 1888, 1890, 1905, 1906, 1921,
1933, 1934, 1940, 1947, 1950, 1957, 1978, 1982, 1983. Of the articles they refer to, only the parts needed here are
encoded: 1804 n.º 1, 1842 n.º 1 a) and n.º 2 (husband), and arts. 8 to 10 of Lei 61/2008 as they bear on art. 1933 n.º 1 f).

## Conventions
* Months and years: `addMonths` / `addYears` of `Law.Civil.GeralObrigacoes` (art. 279 c)). The last day of a period is
  included (it ends at 24 h), so "decorridos dois anos" is true only from the following day.
* The three months of art. 1978 n.º 1 e) are counted back from the request
  (`Law.Prazos.mesesAntes`).
* Days: `dentroDeDias inicio k t`: the day of the event is not counted (art. 279 b)) and day `inicio + k` is included.
* Art. 279 d) ("oito" and "quinze dias" are one and two weeks "em caso de dúvida") is applied to art. 1805 n.º 2 and to
  art. 1957 n.º 2 through `Law.Prazos.ccEff`. Both functions take the number of days as a parameter; the literal
  readings differ by one day (`dia_quinze_leituras`, `antecedencia_leituras`).
* The end of the periods to sue or to apply to the court (arts. 1809, 1841 to 1845, 1866, 1890, 1940
  and 1947), and to answer in a proceeding (art. 1857 n.º 4), passes from a Sunday, a holiday or the
  judicial holidays (arts. 279 e) and 296, `ateFimEmJuizo`, `dentroDeDiasEmJuizo`). The other
  reading: the application may be filed during the judicial holidays, so they are not equated to
  Sundays. The acceptance of art. 1890 is not done in court, and passes only from a Sunday or
  holiday. Every other final day below is the nominal one.
* "maior de n anos" / "mais de n anos" is read continuously: from the day after the n-th birthday (`maisDeAnos`).
  Majority is reached on the 18th birthday (arts. 122, 130).
* Matters left to judgment are `Bool` inputs whose names say what has to be established.

## Readings
* 1805 n.º 1: on the first anniversary of the birth the birth occurred "há um ano" (not "há menos de um ano").
* 1805 n.º 2: a denial after the period does not avoid the "cominação"; the maternity stays open to challenge at any
  time (art. 1807). An answer passed to the function is one already given on the date of evaluation.
* 1843 n.º 2 / 1842 n.º 2: "nos termos gerais" is the three-year action of the husband; where the register was silent
  its three years are counted literally from the establishment of the maternity (art. 1842 n.º 2); the general action is modelled as
  available from then on, so between the end of the six months and that establishment nothing is open to him.
* 1921 n.º 2: read parent by parent like n.º 1.
* 1844 n.º 2: the 90 days limit the filing of a new action; no period is stated there for carrying on a pending one.
* 1857 n.º 4: the notification is asked of the court («requerer judicialmente»), so the answer is
  read as given in that proceeding, an act in court. Two other readings: it may be given in another
  form of n.º 2, out of court, and only a Sunday or holiday moves the end; or the 30 days are a
  procedural period, suspended in the judicial holidays (Lei 41/2013 [anexo] art. 138), and one
  notified on 1 July 2026 has until 16 September, not 1 September.
* 1857 n.º 1: when several adult descendants of a predeceased child are alive, all must assent ("estes").
* 1890 n.ºs 1, 2: the 30 days apply to accepting as well as to applying to the court (n.º 2: "nada tiverem providenciado").
* 1906 n.º 1: the urgency exception belongs to the joint regime, not to the sole exercise decided under n.º 2.
* 1921 n.º 1: "os pais" is applied parent by parent, so that one parent dead and the other impeded for over six months
  is covered; requiring the same ground for both leaves such a child out (`tutela_leituras`).
* 1933 n.º 2: it presupposes that the persons it names are otherwise barred, though n.º 1 does not name the
  insolvent or the "maiores acompanhados"; n.º 1 alone would not bar them, so the insolvent is modelled as limited to
  the person's guard and regency, and the "maior acompanhado" as appointable if that limit is respected or the measures allow.
* 1934 n.º 1 h): "seus colaterais" are blood relatives of the minor, not relatives by marriage.
* 1940 n.º 1: "até cinco anos após a sua maioridade" limits the requests of the council members as well as the pupil's.
* 1978 n.º 1: the court must find both the absence or serious impairment of the bonds and one of the situations a) to e).
* 1978 n.º 4: where b) (prior consent) is also present the bar does not apply.

## Findings
* `herdeiros_reabrem_prazo_extinto` (art. 1940 n.º 2 against art. 1947): the heirs may seek annulment "desde que o
  façam antes de decorrido igual período sobre o falecimento", with no requirement that the pupil died while his own
  five years were running. Literally, the pupil's death reopens for the heirs a right he had already lost. Art. 1947
  states the missing condition for the accounts ("se este falecer antes de decorrido o prazo que lhe seria concedido
  se fosse vivo"). Depends on the literal reading; on the reading that heirs only receive a subsisting right there is
  no gap.
* `alineaF_sem_objecto` (art. 1933 n.º 1 f)): the bar on "Os divorciados e os separados judicialmente de pessoas e bens
  por sua culpa" needs a finding of fault, but Lei 61/2008 revoked the rule under which the judgment declared it
  (art. 1787), except for proceedings already pending. Depends on "por sua culpa" meaning fault declared in the
  divorce or separation judgment, not fault assessed afresh by the court that appoints the tutor (art. 1792 n.º 1 still lets
  the injured spouse claim damages "nos termos gerais" in the common courts, but no judgment declares fault).

## Left out
1841 n.º 3 and 1982 n.º 1 (how the court conducts the hearing, beyond the inputs used); 1906 n.ºs 5, 8 and 9 and
1978 n.ºs 2 and 3 (criteria of judgment, hearing of the child and reference to child-protection law); registry
annotations of 1805 n.º 2 and 1857 n.º 2 a) as separate acts.
-/

namespace Law.Acts.DL_47344_1966.P005
open Law Date
open Law.Civil.GeralObrigacoes (addMonths addYears majorityDate Valid le_addMonths)
open Law.Prazos (ateFimEmJuizo calendario ccEnd ccEndJuizo mesesAntes)

/-- `t` is not later than `k` days after `inicio` (the starting day is not counted). -/
def dentroDeDias (inicio : Date) (k : Nat) (t : Date) : Bool := decide (t.toDays ≤ inicio.toDays + k)

/-- An act in court on `t` is not later than `k` days after `inicio`, with the end passed from a
Sunday, a holiday or the judicial holidays.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def dentroDeDiasEmJuizo (inicio : Date) (k : Nat) (t : Date) : Bool :=
  decide (t.toDays ≤ ccEndJuizo calendario inicio.toDays k)

/-- Not yet 18 on day `t`. -/
def menorEm (nasc t : Date) : Bool := decide (t < majorityDate nasc)

/-- "mais de `n` anos" on day `t`: after the `n`-th birthday. -/
def maisDeAnos (nasc : Date) (n : Nat) (t : Date) : Bool := decide (addYears nasc n < t)

theorem lt_iff_key {a b : Date} : a < b ↔ a.key < b.key := Iff.rfl
theorem le_iff_key {a b : Date} : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-! ## Art. 1805: maternity declared a year or more after birth -/

structure DeclaracaoNascimento where
  nascimento : Date
  declaracao : Date
  maeDeclarante : Bool
  maePresente : Bool
  /-- represented by an attorney with special powers -/
  maeRepresentada : Bool

inductive Notificacao | porFazer | naoPodeSerNotificada | feita (d : Date)
inductive Resposta | nenhuma | confirma | nega (d : Date)
inductive EstadoMaternidade | estabelecida | pendente | semEfeito
  deriving DecidableEq

/-- The fifteen days of art. 1805 n.º 2 counted as two weeks (art. 279 d)). -/
def prazo1805 : Nat := Law.Prazos.ccEff 15

/-- Source: DL 47344/1966 [anexo] art. 1805 n.º 1, n.º 2, n.º 3 (vigor 1978-04-01). State, on day `hoje`, of the maternity
indicated in the birth declaration. Declared within the year: established (art. 1804 n.º 1). A year or more: established
if the mother declares, is present or is represented; otherwise she is personally notified and has `prazo` days to
answer, silence makes the child hers, and denial or impossibility of notification leaves the mention without effect. -/
def maternidadeIndicada (prazo : Nat) (x : DeclaracaoNascimento) (n : Notificacao) (r : Resposta) (hoje : Date) :
    EstadoMaternidade :=
  if x.declaracao < addYears x.nascimento 1 then .estabelecida
  else if x.maeDeclarante || x.maePresente || x.maeRepresentada then .estabelecida
  else match n with
    | .porFazer => .pendente
    | .naoPodeSerNotificada => .semEfeito
    | .feita d => match r with
      | .confirma => .estabelecida
      | .nega e => if dentroDeDias d prazo e then .semEfeito else .estabelecida
      | .nenhuma => if dentroDeDias d prazo hoje then .pendente else .estabelecida

/-- Source: DL 47344/1966 [anexo] art. 1805 n.º 4 (vigor 1978-04-01). Certificates of the birth register may show the
mention of maternity and its annotations only if the mention has not lost its effect. -/
def podeConstarDaCertidao (e : EstadoMaternidade) : Bool := decide (e ≠ .semEfeito)

/-- Cliff at one year: for an absent mother who cannot be notified, the indicated maternity is established if the birth
is declared before the first anniversary and has no effect if it is declared from that day on. -/
theorem cliff_um_ano (p : Nat) (x : DeclaracaoNascimento) (r : Resposta) (hoje : Date)
    (h : (x.maeDeclarante || x.maePresente || x.maeRepresentada) = false) :
    maternidadeIndicada p x .naoPodeSerNotificada r hoje =
      if x.declaracao < addYears x.nascimento 1 then .estabelecida else .semEfeito := by
  simp [maternidadeIndicada, h]

/-- The two counts of "quinze dias" differ for a denial on the fifteenth day: late under art. 279 d) (maternity
established), in time if fifteen days are counted literally (mention without effect). -/
theorem dia_quinze_leituras (x : DeclaracaoNascimento) (d e hoje : Date)
    (h1 : ¬ x.declaracao < addYears x.nascimento 1)
    (h2 : (x.maeDeclarante || x.maePresente || x.maeRepresentada) = false) (he : e.toDays = d.toDays + 15) :
    maternidadeIndicada prazo1805 x (.feita d) (.nega e) hoje = .estabelecida ∧
    maternidadeIndicada 15 x (.feita d) (.nega e) hoje = .semEfeito := by
  simp [maternidadeIndicada, h1, h2, dentroDeDias, he, prazo1805, Law.Prazos.ccEff]

/-! ## Arts. 1809 and 1866: when the official inquiry cannot lead to an action -/

/-- Relationship between two persons, as far as arts. 1809 and 1866 distinguish it. -/
inductive Relacao
  /-- relatives or relatives by marriage in the direct line -/
  | linhaRecta
  /-- blood relatives in the collateral line, with the degree -/
  | parentesColaterais (grau : Nat)
  | outra

/-- Direct line (blood or marriage) or second degree of the collateral line (blood: siblings). -/
def relacaoImpeditiva : Relacao → Bool
  | .linhaRecta => true
  | .parentesColaterais g => g == 2
  | .outra => false

/-- Source: DL 47344/1966 [anexo] art. 1809 a), b) (vigor 1978-04-01). The official maternity action (art. 1808) cannot be
brought if there is a perfilhação and the alleged mother and the perfilhante are so related, or once two years have
passed since the birth. `perfilhante` is `none` when there is no perfilhação. -/
def maternidadeOficiosaVedada (perfilhante : Option Relacao) (nasc propositura : Date) : Bool :=
  perfilhante.any relacaoImpeditiva || !ateFimEmJuizo (addYears nasc 2) propositura

/-- Source: DL 47344/1966 [anexo] art. 1866 a), b) (vigor 1978-04-01). The official paternity action (art. 1865) cannot be
brought if the mother and the alleged father are so related, or once two years have passed since the birth. -/
def paternidadeOficiosaVedada (maeEPretensoPai : Relacao) (nasc propositura : Date) : Bool :=
  relacaoImpeditiva maeEPretensoPai || !ateFimEmJuizo (addYears nasc 2) propositura

/-- The second birthday is 1 August 2025: the actions are open until the end of the judicial
holidays. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (maternidadeOficiosaVedada none ⟨2023, 8, 1⟩) =
      [false, true] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (paternidadeOficiosaVedada .outra ⟨2023, 8, 1⟩) =
      [false, true] := by decide +kernel

/-- The two bars differ only where the parents are closely related, there is no perfilhação and the two years are still
running: then the official maternity action is open and the paternity one is not. -/
theorem vedacoes_diferem_iff (r : Relacao) (n p : Date) :
    (paternidadeOficiosaVedada r n p = true ∧ maternidadeOficiosaVedada none n p = false) ↔
      (relacaoImpeditiva r = true ∧ ateFimEmJuizo (addYears n 2) p = true) := by
  cases h : ateFimEmJuizo (addYears n 2) p <;>
    simp [paternidadeOficiosaVedada, maternidadeOficiosaVedada, h]

/-! ## Arts. 1841, 1843, 1844, 1845: challenging the husband's paternity -/

structure RequerimentoPai where
  /-- the applicant declares himself the father -/
  declaraSePai : Bool
  /-- date from which the paternity of the mother's husband is on the register -/
  paternidadeNoRegisto : Date
  requerimento : Date
  /-- the court, after the necessary inquiries and hearing the mother and the husband where possible, finds the action viable -/
  viabilidadeReconhecida : Bool

/-- Source: DL 47344/1966 [anexo] art. 1841 n.º 1, n.º 2, n.º 4 (vigor 1978-04-01). The Ministério Público may bring the
challenge (and the court sends it the file) when the self-declared father applied to the court within 60 days of the
husband's paternity appearing on the register and the court recognised the viability of the claim. -/
def mpPodeImpugnar (r : RequerimentoPai) : Bool :=
  r.declaraSePai && dentroDeDiasEmJuizo r.paternidadeNoRegisto 60 r.requerimento &&
    r.viabilidadeReconhecida

/-- The sixty days end on 1 August 2025. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (fun d => mpPodeImpugnar ⟨true, ⟨2025, 6, 2⟩, d, true⟩) =
    [true, false] := by decide +kernel

/-- Source: DL 47344/1966 [anexo] art. 1843 n.º 1 (vigor 1978-04-01). Early challenge by the husband of the alleged mother:
the register does not mention the maternity and no more than six months have passed since he learned of the birth. -/
def impugnacaoAntecipada (registoOmisso : Bool) (soubeDoNascimento accao : Date) : Bool :=
  registoOmisso && ateFimEmJuizo (addMonths soubeDoNascimento 6) accao

/-- Source: DL 47344/1966 [anexo] art. 1842 n.º 1 a), n.º 2 (vigor 2025-04-02). Husband's general action: three years from
knowledge of the circumstances pointing to his non-paternity or, where the register did not mention the maternity
(`maternidadeEstabelecida = some e`), three years from its establishment. -/
def impugnacaoGeralMarido (conhecimento : Date) (maternidadeEstabelecida : Option Date) (accao : Date) : Bool :=
  ateFimEmJuizo (addYears (maternidadeEstabelecida.getD conhecimento) 3) accao

/-- The six months end on 10 August 2025 and the three years on 1 August 2025. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (impugnacaoAntecipada true ⟨2025, 2, 10⟩) =
      [true, false] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (impugnacaoGeralMarido ⟨2022, 8, 1⟩ none) =
      [true, false] := by decide +kernel

/-- Source: DL 47344/1966 [anexo] art. 1843 n.º 1, n.º 2 (vigor 1978-04-01). The husband of the alleged mother, when the
register was silent at his knowledge of the birth: early action while it remains silent; once the maternity is
established (day `e`), the general action, whether or not the six months have run out. -/
def maridoPodeImpugnar (soubeDoNascimento : Date) (maternidadeEstabelecida : Option Date) (conhecimento accao : Date) :
    Bool :=
  match maternidadeEstabelecida with
  | none => impugnacaoAntecipada true soubeDoNascimento accao
  | some e => if accao < e then impugnacaoAntecipada true soubeDoNascimento accao
      else impugnacaoGeralMarido conhecimento (some e) accao

/-- Letting the six months pass costs the husband nothing once the maternity is established: the action is open for the
three years that follow, however long ago he learned of the birth. -/
theorem antecipada_nao_preclude (s c e a : Date) (h1 : e ≤ a)
    (h2 : ateFimEmJuizo (addYears e 3) a = true) :
    maridoPodeImpugnar s (some e) c a = true := by
  have : ¬ a < e := fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (lt_iff_key.1 h) (le_iff_key.1 h1))
  simp [maridoPodeImpugnar, impugnacaoGeralMarido, this, h2]

inductive Titular | presumidoPai | mae | filho
  deriving DecidableEq

inductive Familiar
  /-- spouse of the holder, judicially separated or not, and whether she is the child's mother -/
  | conjuge (separadoJudicialmente eMaeDoFilho : Bool)
  | descendente
  | ascendente
  | outro

/-- Source: DL 47344/1966 [anexo] art. 1844 n.º 1 a), b), c) (vigor 1978-04-01). Who may take the place of a deceased holder
of the right to challenge: for the presumed father, spouse not separated and not the child's mother, descendants and
ascendants; for the mother, descendants and ascendants; for the child, spouse not separated and descendants. -/
def legitimado1844 : Titular → Familiar → Bool
  | .presumidoPai, .conjuge sep eMae => !sep && !eMae
  | .presumidoPai, .descendente => true
  | .presumidoPai, .ascendente => true
  | .mae, .descendente => true
  | .mae, .ascendente => true
  | .filho, .conjuge sep _ => !sep
  | .filho, .descendente => true
  | _, _ => false

structure MorteTitular where
  titular : Titular
  morte : Date
  /-- the holder had already brought the action -/
  accaoPendente : Bool
  /-- last day of the holder's own period (arts. 1842 and 1843); `none` if it had not started to run -/
  fimDoPrazoProprio : Option Date
  /-- birth of the child, if after the death -/
  nascimentoPostumo : Option Date

/-- Source: DL 47344/1966 [anexo] art. 1844 n.º 2 a), b) (vigor 1978-04-01). Start of the 90 days: the death or, for the
husband or the mother, the birth of a posthumous child; for the child, always the death. -/
def inicio90 (m : MorteTitular) : Date :=
  match m.titular with
  | .filho => m.morte
  | _ => m.nascimentoPostumo.getD m.morte

/-- Source: DL 47344/1966 [anexo] art. 1844 n.º 1 (vigor 1978-04-01). Carrying on the action the holder left pending. -/
def podeProsseguir (m : MorteTitular) (f : Familiar) : Bool := legitimado1844 m.titular f && m.accaoPendente

/-- Source: DL 47344/1966 [anexo] art. 1844 n.º 1, n.º 2 (vigor 1978-04-01). Bringing the action the holder had not brought:
he must have died before his own period ended, and the right lapses 90 days after `inicio90`. -/
def podeIntentar (m : MorteTitular) (f : Familiar) (accao : Date) : Bool :=
  legitimado1844 m.titular f && !m.accaoPendente && m.fimDoPrazoProprio.all (fun fim => decide (m.morte ≤ fim)) &&
    dentroDeDiasEmJuizo (inicio90 m) 90 accao

/-- Source: DL 47344/1966 [anexo] art. 1845 (vigor 1978-04-01). Justified absence of the holder: the same persons may bring
the action within 180 days of the judgment becoming final. -/
def podeIntentarPorAusencia (ausente : Titular) (f : Familiar) (transito accao : Date) : Bool :=
  legitimado1844 ausente f && dentroDeDiasEmJuizo transito 180 accao

/-- The ninety days end on 10 August 2025 and the hundred and eighty on 9 August 2025. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map
      (podeIntentar ⟨.filho, ⟨2025, 5, 12⟩, false, none, none⟩ .descendente) = [true, false] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map
      (podeIntentarPorAusencia .filho .descendente ⟨2025, 2, 10⟩) = [true, false] := by
  decide +kernel

/-- The relatives' 90 days replace what was left of the holder's period: if the child was already born and the holder died
so early that the 90 days end before his own last day, an action on that last day, open to him, is
closed to them. -/
theorem noventa_dias_encurtam (m : MorteTitular) (f : Familiar) (fim : Date) (hp : m.nascimentoPostumo = none)
    (h : ccEndJuizo calendario m.morte.toDays 90 < fim.toDays) : podeIntentar m f fim = false := by
  have : inicio90 m = m.morte := by unfold inicio90; split <;> simp [hp]
  simp [podeIntentar, dentroDeDiasEmJuizo, this]
  intros
  omega

/-- ... and if he died on his last day they get 90 days that he did not have. -/
theorem noventa_dias_alongam (m : MorteTitular) (f : Familiar) (a : Date) (hp : m.nascimentoPostumo = none)
    (hl : legitimado1844 m.titular f = true) (hn : m.accaoPendente = false)
    (hf : m.fimDoPrazoProprio = some m.morte) (h : a.toDays ≤ m.morte.toDays + 90) : podeIntentar m f a = true := by
  have : inicio90 m = m.morte := by unfold inicio90; split <;> simp [hp]
  have hr : m.morte ≤ m.morte := Nat.le_refl _
  have hd : dentroDeDiasEmJuizo m.morte 90 a = true := by
    simp only [dentroDeDiasEmJuizo, ccEndJuizo, decide_eq_true_eq]
    exact Nat.le_trans h (Law.Prazos.roll_ge _ _)
  simp [podeIntentar, this, hl, hn, hf, hr, hd]

/-! ## Art. 1857: perfilhação of adults -/

inductive FormaAssentimento
  /-- declaration before the registry officer (annotated on the birth and, if any, perfilhação records) -/
  | registoCivil
  | documentoAutenticoOuAutenticado
  /-- term in court; `noProcessoDaPerfilhacao`: in the proceedings in which the perfilhação was made -/
  | termoEmJuizo (noProcessoDaPerfilhacao : Bool)

/-- Source: DL 47344/1966 [anexo] art. 1857 n.º 2 a), b), c) (vigor 2025-04-02). Forms in which assent may be given. The time
(before or after the perfilhação, even after the perfilhante's death) does not matter, so it is not an input. -/
def formaValida : FormaAssentimento → Bool
  | .registoCivil => true
  | .documentoAutenticoOuAutenticado => true
  | .termoEmJuizo noProcesso => noProcesso

/-- A person whose assent is required. -/
structure Assentidor where
  /-- "maior acompanhado" with restrictions on the exercise of personal rights -/
  acompanhadoComRestricoes : Bool
  assentimentoProprio : Option FormaAssentimento
  assentimentoDoAcompanhante : Option FormaAssentimento
  /-- judicial authorisation obtained before the acompanhante's assent -/
  autorizacaoJudicialPrevia : Bool

/-- Source: DL 47344/1966 [anexo] art. 1857 n.º 1 (vigor 2025-04-02). Assent of one person: his own or, if he is under
accompaniment with restrictions on personal rights, his acompanhante's with prior judicial authorisation. -/
def assentiu (a : Assentidor) : Bool :=
  if a.acompanhadoComRestricoes then a.assentimentoDoAcompanhante.any formaValida && a.autorizacaoJudicialPrevia
  else a.assentimentoProprio.any formaValida

inductive Perfilhando
  | filhoMenor
  | filhoMaior (a : Assentidor)
  /-- predeceased child, with the adult descendants who are alive -/
  | predefunto (descendentesMaiores : List Assentidor)

/-- Source: DL 47344/1966 [anexo] art. 1857 n.º 1 (vigor 2025-04-02). Whether the perfilhação produces effects as far as assent
is concerned: an adult child, or the living adult descendants of a predeceased child, must assent. -/
def perfilhacaoEficaz : Perfilhando → Bool
  | .filhoMenor => true
  | .filhoMaior a => assentiu a
  | .predefunto ds => ds.all assentiu

inductive UsoDoRegisto | processoPreliminarDeCasamento | accaoNulidadeOuAnulacaoDeCasamento | notificacaoDoN4 | outro

/-- Source: DL 47344/1966 [anexo] art. 1857 n.º 3 (vigor 2025-04-02). Until the necessary assent is given the record is secret and
may be invoked only for the marriage preliminaries, for annulment or nullity of marriage, or for the request of n.º 4. -/
def registoInvocavel (p : Perfilhando) : UsoDoRegisto → Bool
  | .outro => perfilhacaoEficaz p
  | _ => true

inductive RespostaNotificacao | assente (d : Date) | recusa (d : Date) | nenhuma
inductive EstadoPerfilhacao | aceite | registoCancelado | pendente
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1857 n.º 4 (vigor 2025-04-02). Any interested person may have the perfilhando, his
descendants or legal representatives notified in person to answer within 30 days. Result for one person notified:
accepted on assent or if no answer comes in time, record cancelled on refusal. -/
def resultadoNotificacao (notificacao : Date) (r : RespostaNotificacao) (hoje : Date) : EstadoPerfilhacao :=
  match r with
  | .assente _ => .aceite
  | .recusa d => if dentroDeDiasEmJuizo notificacao 30 d then .registoCancelado else .aceite
  | .nenhuma => if dentroDeDiasEmJuizo notificacao 30 hoje then .pendente else .aceite

/-- Notified on 1 July 2026, the thirtieth day is in the judicial holidays: a refusal is still in
time on 1 September. -/
example : resultadoNotificacao ⟨2026, 7, 1⟩ (.recusa ⟨2026, 9, 1⟩) ⟨2026, 9, 2⟩ =
      .registoCancelado ∧
    resultadoNotificacao ⟨2026, 7, 1⟩ .nenhuma ⟨2026, 9, 1⟩ = .pendente ∧
    resultadoNotificacao ⟨2026, 7, 1⟩ .nenhuma ⟨2026, 9, 2⟩ = .aceite := by
  decide +kernel

/-- Silence reverses its meaning once there is a notification: without it an adult child who has said nothing is not
bound; once the thirty days end the perfilhação is taken as accepted. -/
theorem silencio_apos_notificacao (a : Assentidor) (n hoje : Date) (h1 : a.assentimentoProprio = none)
    (h2 : a.assentimentoDoAcompanhante = none)
    (h : ccEndJuizo calendario n.toDays 30 < hoje.toDays) :
    perfilhacaoEficaz (.filhoMaior a) = false ∧ resultadoNotificacao n .nenhuma hoje = .aceite := by
  constructor
  · simp [perfilhacaoEficaz, assentiu, h1, h2]
  · have : ¬ hoje.toDays ≤ ccEndJuizo calendario n.toDays 30 := by omega
    simp [resultadoNotificacao, dentroDeDiasEmJuizo, this]

/-! ## Art. 1876: surnames of the mother's husband -/

/-- Source: DL 47344/1966 [anexo] art. 1876 n.º 1 (vigor 2025-04-02). Surnames of the mother's husband may be given to a minor
child whose paternity is not established if both spouses declare that wish before the registry officer. -/
def podemAtribuirApelidos (paternidadeEstabelecida : Bool) (nasc hoje : Date)
    (maeDeclaraNoRegisto maridoDeclaraNoRegisto : Bool) : Bool :=
  !paternidadeEstabelecida && menorEm nasc hoje && maeDeclaraNoRegisto && maridoDeclaraNoRegisto

/-- Source: DL 47344/1966 [anexo] art. 1876 n.º 2 (vigor 2025-04-02). The child may ask for the removal of those surnames in the
two years after majority. -/
def podeEliminarApelidos (apelidosDoMaridoAtribuidos : Bool) (nasc pedido : Date) : Bool :=
  apelidosDoMaridoAtribuidos && decide (majorityDate nasc ≤ pedido) && decide (pedido ≤ addYears (majorityDate nasc) 2)

/-! ## Arts. 1886, 1888, 1890: religion, administration of property, liberalities -/

/-- Source: DL 47344/1966 [anexo] art. 1886 (vigor 1978-04-01). The parents decide on the religious education of children under
sixteen. -/
def paisDecidemEducacaoReligiosa (nasc hoje : Date) : Bool := decide (hoje < addYears nasc 16)

structure BemDoFilho where
  /-- comes from a succession from which the parents were excluded for unworthiness or disinheritance -/
  deSucessaoComPaisExcluidos : Bool
  porDoacaoOuSucessao : Bool
  contraVontadeDosPais : Bool
  /-- left or given with exclusion of the parents' administration -/
  comExclusaoDaAdministracao : Bool
  /-- part of the child's reserved share (legítima) -/
  legitima : Bool
  adquiridoPeloTrabalhoDoFilho : Bool
  aquisicao : Date

/-- Source: DL 47344/1966 [anexo] art. 1888 n.º 1 a) to d), n.º 2 (vigor 1978-04-01). Property of the child that the parents do
not administer. The field `legitima` is not used: under n.º 2 the exclusion of c) is valid for the legítima too. -/
def excluidoDaAdministracao (nasc : Date) (b : BemDoFilho) : Bool :=
  b.deSucessaoComPaisExcluidos || (b.porDoacaoOuSucessao && b.contraVontadeDosPais) ||
  (b.porDoacaoOuSucessao && b.comExclusaoDaAdministracao) ||
  (b.adquiridoPeloTrabalhoDoFilho && maisDeAnos nasc 16 b.aquisicao)

inductive Liberalidade
  | heranca
  | legado
  | doacao (necessitaDeSerAceite : Bool)

/-- Source: DL 47344/1966 [anexo] art. 1890 n.º 1 (vigor 1995-03-01). Liberalities on which the parents must act. -/
def exigeProvidencia : Liberalidade → Bool
  | .doacao necessita => necessita
  | _ => true

inductive ProvidenciaPais
  | aceitam
  /-- application to the court for authorisation to accept or to reject -/
  | requeremAutorizacao

/-- What discharges the parents' duty: accepting, if they may lawfully do so alone, or applying to
the court for authorisation to accept or reject, within 30 days of the opening of the succession or
the offer of donation (`inicio`, n.º 2). Only the application passes from the judicial holidays.
Source: DL 47344/1966 [anexo] art. 1890 n.ºs 1 and 2 (vigor 1995-03-01). -/
def cumpremDever (podemAceitarLegalmente : Bool) (inicio : Date) (p : ProvidenciaPais) (t : Date) :
    Bool :=
  match p with
  | .aceitam => podemAceitarLegalmente && decide (t.toDays ≤ ccEnd calendario inicio.toDays 30)
  | .requeremAutorizacao => dentroDeDiasEmJuizo inicio 30 t

/-- The thirty days end on Wednesday, 6 August 2025: the acceptance ends there, and the application
to the court on 1 September. -/
example : [⟨2025, 8, 6⟩, ⟨2025, 8, 7⟩].map (cumpremDever true ⟨2025, 7, 7⟩ .aceitam) =
      [true, false] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (cumpremDever true ⟨2025, 7, 7⟩ .requeremAutorizacao) =
      [true, false] := by decide +kernel

inductive Requerente1890 | filho | parenteDoFilho | ministerioPublico | doador | interessadoNosBensDeixados | outro

/-- Request that the court notify the parents to act: open to the child, any relative, the
Ministério Público, the donor or a person interested in the property, once the 30 days have passed
without any step by the parents, who until then may still apply to the court.
Source: DL 47344/1966 [anexo] art. 1890 n.º 2 (vigor 1995-03-01). -/
def podeRequererNotificacao (l : Liberalidade) (inicio : Date) (paisProvidenciaram : Bool) (q : Requerente1890)
    (t : Date) : Bool :=
  exigeProvidencia l && !dentroDeDiasEmJuizo inicio 30 t && !paisProvidenciaram &&
    (match q with | .outro => false | _ => true)

example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map
    (podeRequererNotificacao .heranca ⟨2025, 7, 7⟩ false .filho) = [false, true] := by
  decide +kernel

inductive Desfecho1890 | pendente | segueDeclaracaoDosPais | aceite | rejeitada
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1890 n.º 3 (vigor 1995-03-01). After the notification, with a period set by the court
ending on `fimDoPrazoFixado`: if the parents declare nothing the liberality is taken as accepted, unless the court finds
rejection more convenient for the minor. -/
def desfecho1890 (fimDoPrazoFixado : Date) (paisDeclararam : Option Date) (rejeicaoMaisConveniente : Bool) (hoje : Date) :
    Desfecho1890 :=
  if paisDeclararam.any (fun d => decide (d ≤ fimDoPrazoFixado)) then .segueDeclaracaoDosPais
  else if hoje ≤ fimDoPrazoFixado then .pendente
  else if rejeicaoMaisConveniente then .rejeitada else .aceite

/-- Source: DL 47344/1966 [anexo] art. 1890 n.º 4 (vigor 1995-03-01). In the proceedings in which the parents ask for the
authorisation they need to accept an inheritance they may also ask for authorisation to agree the out-of-court
partition (first component) and for a special curator to sign it for the minor, if they are themselves co-heirs with him
or several incapable persons they represent are (second component). -/
def pedidosCumulaveis (pedemAutorizacaoParaAceitarHeranca necessitamDela paisConcorremComOMenor
    variosIncapazesRepresentadosConcorrem : Bool) : Bool × Bool :=
  let base := pedemAutorizacaoParaAceitarHeranca && necessitamDela
  (base, base && (paisConcorremComOMenor || variosIncapazesRepresentadosConcorrem))

/-! ## Arts. 1905 and 1906: maintenance and parental responsibilities after divorce -/

inductive FimDaUniao | divorcio | separacaoJudicialDePessoasEBens | declaracaoDeNulidade | anulacao

inductive RegulacaoAlimentos | acordoHomologado | homologacaoRecusada | semAcordo
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1905 n.º 1 (vigor 2015-10-01). In each of the cases of `FimDaUniao` the child's maintenance
and how it is paid are set by the parents' agreement, subject to homologation, which is refused if the agreement does
not match the minor's interest. -/
def regulacaoAlimentos (_caso : FimDaUniao) (haAcordo correspondeAoInteresseDoMenor : Bool) : RegulacaoAlimentos :=
  if haAcordo then (if correspondeAoInteresseDoMenor then .acordoHomologado else .homologacaoRecusada) else .semAcordo

/-- Source: DL 47344/1966 [anexo] art. 1905 n.º 2 (vigor 2015-10-01). Whether the pension fixed during minority is deemed to continue
on day `hoje`, after majority and before the 25th birthday: not if the education or training is already concluded, was
freely interrupted, or the debtor proves that requiring the pension is unreasonable. -/
def pensaoMantem (fixadaNaMenoridade : Bool) (nasc hoje : Date)
    (formacaoConcluida livrementeInterrompida obrigadoProvaIrrazoabilidade : Bool) : Bool :=
  fixadaNaMenoridade && decide (majorityDate nasc ≤ hoje) && decide (hoje < addYears nasc 25) &&
  !formacaoConcluida && !livrementeInterrompida && !obrigadoProvaIrrazoabilidade

inductive Progenitor | A | B
  deriving DecidableEq

inductive Questao
  /-- matter of particular importance for the child's life -/
  | particularImportancia
  /-- act of the child's everyday life -/
  | vidaCorrente

structure Exercicio where
  /-- n.º 2: the court, by reasoned decision, found joint exercise contrary to the child's interests and chose this parent -/
  exclusivo : Option Progenitor
  /-- the child habitually lives with this parent (both, in alternating residence: n.º 6) -/
  resideCom : Progenitor → Bool

structure ActoParental where
  questao : Questao
  acordoDoOutro : Bool
  urgenciaManifesta : Bool
  /-- the child is temporarily with the parent who acts -/
  filhoTemporariamenteConsigo : Bool
  /-- contradicts the most relevant educational guidelines set by the parent with whom the child habitually lives -/
  contrariaOrientacoesMaisRelevantes : Bool

/-- Source: DL 47344/1966 [anexo] art. 1906 n.º 1, n.º 2, n.º 3 (vigor 2020-12-01). Whether parent `p` may properly take the act:
particular importance, both together, or either alone in manifest urgency, unless the court gave the exercise to one;
everyday life, the parent with whom the child habitually lives, or the one with whom the child temporarily is,
who must not contradict the other's main guidelines. -/
def podeActuar (e : Exercicio) (p : Progenitor) (a : ActoParental) : Bool :=
  match a.questao with
  | .particularImportancia =>
    match e.exclusivo with
    | some q => decide (p = q)
    | none => a.acordoDoOutro || a.urgenciaManifesta
  | .vidaCorrente => e.resideCom p || (a.filhoTemporariamenteConsigo && !a.contrariaOrientacoesMaisRelevantes)

/-- Source: DL 47344/1966 [anexo] art. 1906 n.º 1 (vigor 2020-12-01). A parent who acted alone in manifest urgency in a matter of
particular importance must inform the other as soon as possible. -/
def deveInformarOutro (e : Exercicio) (a : ActoParental) : Bool :=
  match a.questao with
  | .particularImportancia => e.exclusivo.isNone && a.urgenciaManifesta && !a.acordoDoOutro
  | .vidaCorrente => false

/-- Source: DL 47344/1966 [anexo] art. 1906 n.º 4 (vigor 2020-12-01). The parent who has the exercise in everyday matters may act
himself or delegate. -/
def podeDelegarVidaCorrente (e : Exercicio) (p : Progenitor) (filhoTemporariamenteConsigo : Bool) : Bool :=
  e.resideCom p || filhoTemporariamenteConsigo

/-- Source: DL 47344/1966 [anexo] art. 1906 n.º 6 (vigor 2020-12-01). The court may order alternating residence when it serves the
child's best interest, all relevant circumstances weighed; the parents' agreement is not a condition. -/
def podeFixarResidenciaAlternada (superiorInteresse circunstanciasPonderadas _mutuoAcordo : Bool) : Bool :=
  superiorInteresse && circunstanciasPonderadas

/-- Source: DL 47344/1966 [anexo] art. 1906 n.º 7 (vigor 2020-12-01). A parent who does not exercise all the responsibilities has
the right to be informed of how they are exercised. -/
def direitoASerInformado (exerceQuestoesImportantes exerceVidaCorrente : Bool) : Bool :=
  !(exerceQuestoesImportantes && exerceVidaCorrente)

/-- Sole exercise under n.º 2 does not reach everyday life: a parent excluded from the important matters still acts in
everyday ones while the child is with him, within the other's main guidelines. -/
theorem exclusivo_nao_abrange_vida_corrente (e : Exercicio) (p q : Progenitor) (a : ActoParental)
    (he : e.exclusivo = some q) (hpq : p ≠ q) (ht : a.filhoTemporariamenteConsigo = true)
    (ho : a.contrariaOrientacoesMaisRelevantes = false) :
    podeActuar e p { a with questao := .particularImportancia } = false ∧
    podeActuar e p { a with questao := .vidaCorrente } = true := by
  simp [podeActuar, he, hpq, ht, ho]

/-! ## Art. 1921: minors subject to tutelage -/

structure SituacaoPai where
  falecido : Bool
  /-- inhibited from parental responsibility as regards the child's person -/
  inibidoQuantoAPessoa : Bool
  /-- since when he or she is in fact prevented from exercising it -/
  impedidoDeFactoDesde : Option Date
  incognito : Bool

inductive AlineaTutela | a | b | c | d

/-- Source: DL 47344/1966 [anexo] art. 1921 n.º 1 a) to d) (vigor 2009-09-16). The grounds, for one parent: dead; inhibited as to
the child's person; in fact impeded for more than six months; unknown. -/
def fundamentoTutela (s : SituacaoPai) (hoje : Date) : AlineaTutela → Bool
  | .a => s.falecido
  | .b => s.inibidoQuantoAPessoa
  | .c => s.impedidoDeFactoDesde.any (fun d => decide (addMonths d 6 < hoje))
  | .d => s.incognito

def alineas1921 : List AlineaTutela := [.a, .b, .c, .d]

/-- Source: DL 47344/1966 [anexo] art. 1921 n.º 1, n.º 3 (vigor 2009-09-16). The minor is necessarily subject to tutelage if each
parent is in one of the situations of n.º 1 and no civil sponsorship (apadrinhamento civil) has been constituted. -/
def sujeitoATutela (nasc hoje : Date) (pai mae : SituacaoPai) (apadrinhamentoCivil : Bool) : Bool :=
  menorEm nasc hoje && !apadrinhamentoCivil && alineas1921.any (fundamentoTutela pai hoje) &&
    alineas1921.any (fundamentoTutela mae hoje)

/-- Narrow reading of the same n.º 1: both parents in the same situation. -/
def sujeitoATutelaMesmaAlinea (nasc hoje : Date) (pai mae : SituacaoPai) (apadrinhamentoCivil : Bool) : Bool :=
  menorEm nasc hoje && !apadrinhamentoCivil &&
    alineas1921.any (fun al => fundamentoTutela pai hoje al && fundamentoTutela mae hoje al)

/-- Source: DL 47344/1966 [anexo] art. 1921 n.º 2 (vigor 2009-09-16). When the parents are in fact impeded the Ministério Público must
take the measures needed to protect the minor, however short the impediment; it may have a person appointed for the
minor's urgent or manifestly beneficial transactions. Read parent by parent as in n.º 1: at least one parent is in fact
impeded (for any time) and the other is impeded too or is dead, inhibited or unknown. -/
def mpDeveProvidenciar (pai mae : SituacaoPai) : Bool :=
  let faltaDeFacto := fun (s : SituacaoPai) => s.impedidoDeFactoDesde.isSome
  let outroFundamento := fun (s : SituacaoPai) => s.falecido || s.inibidoQuantoAPessoa || s.incognito
  (faltaDeFacto pai || faltaDeFacto mae) && (faltaDeFacto pai || outroFundamento pai) &&
    (faltaDeFacto mae || outroFundamento mae)

/-- The readings differ: one parent dead and the other (not dead, inhibited or unknown) impeded for over six months gives
tutelage parent by parent and none if the situation must be the same. -/
theorem tutela_leituras (nasc hoje d : Date) (h : menorEm nasc hoje = true) (hd : addMonths d 6 < hoje) :
    let pai : SituacaoPai := ⟨true, false, none, false⟩
    let mae : SituacaoPai := ⟨false, false, some d, false⟩
    sujeitoATutela nasc hoje pai mae false = true ∧ sujeitoATutelaMesmaAlinea nasc hoje pai mae false = false := by
  simp [sujeitoATutela, sujeitoATutelaMesmaAlinea, alineas1921, fundamentoTutela, h, hd]

/-! ## Arts. 1933, 1934, 1950: who may, must and may cease to be tutor -/

/-- Scope of an inhibition, suspension or removal. -/
inductive Ambito
  | nenhum
  /-- only as regards the administration of property -/
  | soBens
  /-- wholly, or as regards the person -/
  | pessoa
  deriving DecidableEq

/-- Pending or past suit: `emCurso`, or the date on which it ended. -/
inductive Demanda | nunca | emCurso | terminada (d : Date)

/-- A suit is pending, or there was one less than five years ago. -/
def demandaRelevante (hoje : Date) : Demanda → Bool
  | .nunca => false
  | .emCurso => true
  | .terminada d => decide (hoje < addYears d 5)

/-- Divorce or judicial separation of the person considered. -/
structure FimCasamento where
  inicioDoProcesso : Date
  /-- the judgment declares this spouse at fault -/
  culpaDeclarada : Bool

structure CandidatoTutor where
  nascimento : Date
  perturbacaoMentalNotoria : Bool
  mauProcedimentoOuModoDeVidaDesconhecido : Bool
  /-- inhibited, or wholly or partly suspended, from parental responsibility -/
  inibidoOuSuspensoResponsabilidades : Ambito
  /-- removed from another tutelage for breach of its duties -/
  removidoDeOutraTutela : Ambito
  /-- suspended from another tutelage, or removed or suspended as member of a family council, for breach of its duties -/
  suspensoDeTutelaOuAfastadoDeVogal : Bool
  divorcioOuSeparacao : Option FimCasamento
  demandaPropria : Demanda
  /-- suit of his parents, children or spouse with the minor or the minor's parents -/
  demandaDePaisFilhosOuConjuge : Demanda
  inimigoPessoalDoMenorOuPais : Bool
  excluidoPeloPaiOuMae : Bool
  /-- judge or public prosecutor serving in the comarca of the minor's domicile or of the minor's property -/
  magistradoNaComarca : Bool
  maiorAcompanhado : Bool
  insolvente : Bool

/-- Source: DL 47344/1966 [anexo] art. 1933 n.º 1 a) to l) (vigor 2025-04-02). Bars to being tutor that n.º 2 does not relax. The cases
of d) and e) limited to the administration of property are in `limitado1933`. -/
def impedidoTutor (c : CandidatoTutor) (hoje : Date) : Bool :=
  menorEm c.nascimento hoje || c.perturbacaoMentalNotoria || c.mauProcedimentoOuModoDeVidaDesconhecido ||
  decide (c.inibidoOuSuspensoResponsabilidades = .pessoa) || decide (c.removidoDeOutraTutela = .pessoa) ||
  c.suspensoDeTutelaOuAfastadoDeVogal || c.divorcioOuSeparacao.any (·.culpaDeclarada) ||
  demandaRelevante hoje c.demandaPropria || demandaRelevante hoje c.demandaDePaisFilhosOuConjuge ||
  c.inimigoPessoalDoMenorOuPais || c.excluidoPeloPaiOuMae || c.magistradoNaComarca

/-- Source: DL 47344/1966 [anexo] art. 1933 n.º 2 (vigor 2025-04-02). Insolvent persons and those inhibited, suspended or removed only as
to property: they may be tutor only for the guard and regency of the minor's person. -/
def limitado1933 (c : CandidatoTutor) : Bool :=
  c.insolvente || decide (c.inibidoOuSuspensoResponsabilidades = .soBens) || decide (c.removidoDeOutraTutela = .soBens)

/-- Source: DL 47344/1966 [anexo] art. 1933 n.º 1, n.º 2 (vigor 2025-04-02). Whether the person may be appointed tutor.
`soPessoa`: the office is limited to the guard and regency of the minor's person. A maior acompanhado may also be appointed
without that limit if the accompaniment measures allow it. -/
def podeSerTutor (c : CandidatoTutor) (hoje : Date) (soPessoa medidasDeAcompanhamentoPermitem : Bool) : Bool :=
  !impedidoTutor c hoje && (!limitado1933 c || soPessoa) &&
    (!c.maiorAcompanhado || soPessoa || medidasDeAcompanhamentoPermitem)

/-- Source: Lei 61/2008 [decreto] art. 8, art. 9, art. 10 (vigor 2008-10-31). A divorce or separation judgment could declare fault (art. 1787
of the Código Civil) only in proceedings begun before 2008-11-30, when its revocation took effect. -/
def sentencaPodeDeclararCulpa (inicioDoProcesso : Date) : Bool := decide (inicioDoProcesso < ⟨2008, 11, 30⟩)

/-- **Finding**: if fault can only have been declared where the law allowed it, alínea f) bars nobody whose divorce or
separation proceedings began on or after 2008-11-30. -/
theorem alineaF_sem_objecto (f : FimCasamento)
    (legal : f.culpaDeclarada = true → sentencaPodeDeclararCulpa f.inicioDoProcesso = true)
    (h : (⟨2008, 11, 30⟩ : Date) ≤ f.inicioDoProcesso) :
    (some f).any (·.culpaDeclarada) = false := by
  cases hc : f.culpaDeclarada with
  | false => simp [hc]
  | true =>
    have h1 := legal hc
    simp only [sentencaPodeDeclararCulpa, decide_eq_true_eq] at h1
    exact absurd (lt_iff_key.1 h1) (Nat.not_lt.2 (le_iff_key.1 h))

inductive CausaEscusa | a | b | c | d | e | f | g | h | i

def causasEscusa : List CausaEscusa := [.a, .b, .c, .d, .e, .f, .g, .h, .i]

inductive RelacaoComMenor
  | parenteOuAfimLinhaRecta
  | colateral (grau : Nat)
  | nenhuma

structure SituacaoEscusa where
  nascimento : Date
  presidenteOuMembroDoGoverno : Bool
  /-- bishop, priest with cure of souls, or religious living in community -/
  ministroOuReligioso : Bool
  militarEmServicoActivo : Bool
  resideForaDaComarcaDaMaiorParteDosBens : Bool
  tutelaSoDaPessoa : Bool
  bensDeReduzidoValor : Bool
  descendentesACargo : Nat
  exerceOutraTutelaOuCuratela : Bool
  relacao : RelacaoComMenor
  /-- cannot act without serious inconvenience or loss because of illness, absorbing occupation or lack of means -/
  graveIncomodoOuPrejuizo : Bool

/-- Source: DL 47344/1966 [anexo] art. 1934 n.º 1 a) to i) (vigor 1978-04-01). The grounds for being excused from tutelage. -/
def causaEscusa (s : SituacaoEscusa) (hoje : Date) : CausaEscusa → Bool
  | .a => s.presidenteOuMembroDoGoverno
  | .b => s.ministroOuReligioso
  | .c => s.militarEmServicoActivo
  | .d => s.resideForaDaComarcaDaMaiorParteDosBens && !s.tutelaSoDaPessoa && !s.bensDeReduzidoValor
  | .e => decide (3 < s.descendentesACargo)
  | .f => s.exerceOutraTutelaOuCuratela
  | .g => maisDeAnos s.nascimento 65 hoje
  | .h => match s.relacao with
    | .parenteOuAfimLinhaRecta => false
    | .colateral g => decide (4 < g)
    | .nenhuma => true
  | .i => s.graveIncomodoOuPrejuizo

/-- Source: DL 47344/1966 [anexo] art. 1934 n.º 1 (vigor 1978-04-01). Any one ground is enough. -/
def podeEscusarSe (s : SituacaoEscusa) (hoje : Date) : Bool := causasEscusa.any (causaEscusa s hoje)

/-- Source: DL 47344/1966 [anexo] art. 1934 n.º 2 (vigor 1978-04-01). A person excused on ground `motivo` may be compelled to accept
once that ground has ceased. -/
def podeSerCompelido (motivo : CausaEscusa) (s : SituacaoEscusa) (hoje : Date) : Bool := !causaEscusa s hoje motivo

/-- Source: DL 47344/1966 [anexo] art. 1950 a), b) (vigor 1978-04-01). At the tutor's request the court may release him: a) if a ground
for excuse has arisen since he accepted; b) after three years, if a ground he could have invoked when he accepted still
exists. `s0` is his situation on acceptance, `s` the present one. -/
def podeSerExonerado (s0 s : SituacaoEscusa) (aceitacao hoje : Date) : Bool :=
  causasEscusa.any (fun x => causaEscusa s hoje x && !causaEscusa s0 aceitacao x) ||
  (decide (addYears aceitacao 3 < hoje) && causasEscusa.any (fun x => causaEscusa s hoje x && causaEscusa s0 aceitacao x))

/-- A tutor who accepted although he had grounds for excuse, and has acquired no other, is held for three years; after
them he may be released exactly when he could be excused today. -/
theorem exoneracao_sem_causa_nova (s0 s : SituacaoEscusa) (a t : Date)
    (h : ∀ x, causaEscusa s t x = true → causaEscusa s0 a x = true) :
    podeSerExonerado s0 s a t = (decide (addYears a 3 < t) && podeEscusarSe s t) := by
  have h1 : (fun x => causaEscusa s t x && !causaEscusa s0 a x) = fun _ => false := by
    funext x; cases hx : causaEscusa s t x <;> simp; exact h x hx
  have h2 : (fun x => causaEscusa s t x && causaEscusa s0 a x) = causaEscusa s t := by
    funext x; cases hx : causaEscusa s t x <;> simp; exact h x hx
  simp only [podeSerExonerado, podeEscusarSe, h1, h2]
  simp [causasEscusa]

/-! ## Arts. 1940 and 1947: acts of the tutor without authorisation; accounts -/

/-- Alíneas of art. 1938 n.º 1 (acts of the tutor that need the court's authorisation). -/
inductive Alinea1938 | a | b | c | d | e | f

def anulavel1940 : Alinea1938 → Bool
  | .a | .b | .c | .d => true
  | .e | .f => false

inductive Requerente1940 | tribunalOficiosamente | vogalDoConselhoDeFamilia | pupilo | herdeiroDoPupilo

/-- Source: DL 47344/1966 [anexo] art. 1940 n.º 1, n.º 2 (vigor 2025-04-02). Whether the annulment of an act done without authorisation may
be ordered or requested on day `t`: by the court of its own motion while the pupil is a minor; by a member of the family
council or the pupil until five years after majority; by the heirs until five years after the pupil's death. -/
def podeAnular (al : Alinea1938) (autorizado : Bool) (nasc : Date) (morte : Option Date) (q : Requerente1940) (t : Date) :
    Bool :=
  anulavel1940 al && !autorizado &&
  (match q with
  | .tribunalOficiosamente => menorEm nasc t && morte.all (fun m => decide (t ≤ m))
  | .vogalDoConselhoDeFamilia => ateFimEmJuizo (addYears (majorityDate nasc) 5) t
  | .pupilo => ateFimEmJuizo (addYears (majorityDate nasc) 5) t &&
      morte.all (fun m => decide (t ≤ m))
  | .herdeiroDoPupilo => morte.any (fun m => decide (m ≤ t) && ateFimEmJuizo (addYears m 5) t))

/-- Of age on 3 August 2020: the five years end on a Sunday in the judicial holidays. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (podeAnular .a false ⟨2002, 8, 3⟩ none .pupilo) =
    [true, false] := by decide +kernel

/-- Source: DL 47344/1966 [anexo] art. 1940 n.º 3 (vigor 2025-04-02). The court must of its own motion stay an action that the tutor brought in
breach of art. 1938 n.º 1 e), from the service of process until the authorisation is granted. -/
def instanciaSuspensa (accaoCareciaDeAutorizacao reuCitado autorizacaoConcedida : Bool) : Bool :=
  accaoCareciaDeAutorizacao && reuCitado && !autorizacaoConcedida

/-- Source: DL 47344/1966 [anexo] art. 1940 n.º 4 (vigor 2025-04-02). Liability of the tutor for a loss resulting from running the pupil's
commercial or industrial establishment: without authorisation, every loss, even accidental; with it, the general rule of
wilfulness or fault (art. 1945 n.º 1). -/
def tutorRespondePelaExploracao (autorizado doloOuCulpa : Bool) : Bool := !autorizado || doloOuCulpa

inductive Impugnante1947 | pupilo | herdeiroDoPupilo

/-- Source: DL 47344/1966 [anexo] art. 1947 (vigor 2025-04-02). Judicial challenge of approved accounts: by the pupil in the two years after
majority; by the heirs within two years of his death, if he died before his own period had run out. -/
def podeImpugnarContas (nasc : Date) (morte : Option Date) (q : Impugnante1947) (t : Date) : Bool :=
  match q with
  | .pupilo => decide (majorityDate nasc ≤ t) && ateFimEmJuizo (addYears (majorityDate nasc) 2) t &&
      morte.all (fun m => decide (t ≤ m))
  | .herdeiroDoPupilo => morte.any (fun m =>
      ateFimEmJuizo (addYears (majorityDate nasc) 2) m && decide (m ≤ t) &&
        ateFimEmJuizo (addYears m 2) t)

/-- Of age on 1 August 2023: the two years end on 1 August 2025. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (podeImpugnarContas ⟨2005, 8, 1⟩ none .pupilo) =
    [true, false] := by decide +kernel

/-- Five years after a date are not before it, in day numbers. -/
theorem toDays_le_cinco_anos (m : Date) (hm : Valid m) : m.toDays ≤ (addYears m 5).toDays := by
  obtain ⟨h1, h2, _, h4⟩ := hm
  have hd := Law.Civil.GeralObrigacoes.dim_le m.y m.m
  have e1 : (m.y * 12 + (m.m - 1) + 12 * 5) / 12 = m.y + 5 := by omega
  have e2 : (m.y * 12 + (m.m - 1) + 12 * 5) % 12 + 1 = m.m := by omega
  simp only [addYears, addMonths, Law.Civil.GeralObrigacoes.monthIndex, e1, e2, toDays]
  split <;> omega

/-- **Finding**: literally, when the pupil dies after his five years have run out, the annulment he could no longer seek on
that day is open to his heirs; for the accounts (art. 1947) a death after the pupil's period gives the heirs nothing. -/
theorem herdeiros_reabrem_prazo_extinto (al : Alinea1938) (hal : anulavel1940 al = true) (nasc m : Date) (hm : Valid m)
    (h5 : ateFimEmJuizo (addYears (majorityDate nasc) 5) m = false) :
    podeAnular al false nasc (some m) .pupilo m = false ∧
    podeAnular al false nasc (some m) .herdeiroDoPupilo m = true := by
  have h2 : ateFimEmJuizo (addYears m 5) m = true :=
    Law.Prazos.ateFimEmJuizo_of_le _ _ (toDays_le_cinco_anos m hm)
  have h3 : m ≤ m := Nat.le_refl _
  simp [podeAnular, hal, h5, h2, h3]

theorem contas_nao_reabrem (nasc m t : Date)
    (h : ateFimEmJuizo (addYears (majorityDate nasc) 2) m = false) :
    podeImpugnarContas nasc (some m) .herdeiroDoPupilo t = false := by
  simp [podeImpugnarContas, h]

/-! ## Art. 1957: convening the family council -/

inductive Convocante
  | tribunal | ministerioPublico | vogal | tutor | administradorDeBens | parenteDoMenor
  /-- the minor, with the date of birth -/
  | proprioMenor (nasc : Date)
  | outro

/-- Source: DL 47344/1966 [anexo] art. 1957 n.º 1 (vigor 1978-04-01). Who may order or request the meeting; the minor only when over
sixteen. -/
def podeConvocar (hoje : Date) : Convocante → Bool
  | .proprioMenor nasc => maisDeAnos nasc 16 hoje
  | .outro => false
  | _ => true

/-- Source: DL 47344/1966 [anexo] art. 1957 n.º 2 (vigor 1978-04-01). The notice states the main object of the meeting and is sent to each
member `antecedencia` days ahead (`Law.Prazos.ccEff 8`, i.e. a week, under art. 279 d)). -/
def convocatoriaRegular (antecedencia : Nat) (indicaObjecto : Bool) (envios : List Date) (reuniao : Date) : Bool :=
  indicaObjecto && envios.all (fun e => decide (e.toDays + antecedencia ≤ reuniao.toDays))

/-- A notice sent exactly seven days ahead is in time under art. 279 d) and late if eight days are counted literally. -/
theorem antecedencia_leituras (e r : Date) (h : r.toDays = e.toDays + 7) :
    convocatoriaRegular (Law.Prazos.ccEff 8) true [e] r = true ∧ convocatoriaRegular 8 true [e] r = false := by
  simp [convocatoriaRegular, Law.Prazos.ccEff, h]

inductive ResultadoReuniao
  | deliberaOConselho
  | novaConvocacao
  /-- the Ministério Público decides; the flag says whether a member is present and must be heard -/
  | decideMinisterioPublico (ouveOutroVogal : Bool)
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1957 n.º 3 (vigor 1978-04-01). Effect of absences among the two members of the council (art. 1951):
first time, a new date; again, the Ministério Público decides after hearing the other member, if present. -/
def resultadoReuniao (segundaConvocacao vogal1Presente vogal2Presente : Bool) : ResultadoReuniao :=
  if vogal1Presente && vogal2Presente then .deliberaOConselho
  else if !segundaConvocacao then .novaConvocacao
  else .decideMinisterioPublico (vogal1Presente || vogal2Presente)

/-- Source: DL 47344/1966 [anexo] art. 1957 n.º 4 (vigor 1978-04-01). A member absent without justification is liable for the loss that the
minor suffers from the absence. -/
def faltosoResponde (faltou justificada danoDoMenorPelaFalta : Bool) : Bool := faltou && !justificada && danoDoMenorPelaFalta

/-! ## Arts. 1978, 1982, 1983: entrusting a child for adoption; consent -/

inductive Situacao1978 | a | b | c | d | e

structure Crianca1978 where
  paisIncognitosOuFalecidos : Bool
  consentimentoPrevio : Bool
  abandonadaPelosPais : Bool
  /-- by act or omission, even through manifest incapacity due to mental illness, the parents seriously endanger the child's
  safety, health, training, education or development -/
  paisPoemEmPerigoGrave : Bool
  /-- taken in by a private person, an institution or a foster family -/
  acolhida : Bool
  /-- start of the parents' manifest and uninterrupted lack of interest, serious enough to compromise the quality and
  continuity of the bonds -/
  desinteresseDesde : Option Date

/-- Source: DL 47344/1966 [anexo] arts. 1978 n.º 1 a) to e) and 279 c) (vigor 1900-01-01). The
objective situations. In e) the lack of interest must cover at least the three months before the
request, counted back from it. -/
def situacao1978 (c : Crianca1978) (pedido : Date) : Situacao1978 → Bool
  | .a => c.paisIncognitosOuFalecidos
  | .b => c.consentimentoPrevio
  | .c => c.abandonadaPelosPais
  | .d => c.paisPoemEmPerigoGrave
  | .e => c.acolhida && c.desinteresseDesde.any (fun d => decide (d ≤ mesesAntes pedido 3))

/-- Request on 28 February: the three months start on 28 November, and a lack of interest since the
30th does not cover them. -/
example :
    let crianca := fun d : Date => Crianca1978.mk false false false false true (some d)
    situacao1978 (crianca ⟨2025, 11, 28⟩) ⟨2026, 2, 28⟩ .e = true ∧
    situacao1978 (crianca ⟨2025, 11, 30⟩) ⟨2026, 2, 28⟩ .e = false := by decide

inductive Guardiao | ascendente | colateral (grau : Nat) | tutor | outro

structure Convivencia where
  guardiao : Guardiao
  viveComEACargo : Bool
  guardiaoPoeEmPerigoGrave : Bool
  /-- the court finds the situation unfit to secure the child's interest sufficiently -/
  situacaoInadequada : Bool

/-- Source: DL 47344/1966 [anexo] art. 1978 n.º 4 (vigor 1900-01-01). The child lives with and is in the charge of an ascendant, a collateral up
to the third degree or a tutor, who do not seriously endanger the child, in a situation the court does not find unfit. -/
def convivenciaImpeditiva (v : Convivencia) : Bool :=
  (match v.guardiao with | .ascendente => true | .colateral g => decide (g ≤ 3) | .tutor => true | .outro => false) &&
  v.viveComEACargo && !v.guardiaoPoeEmPerigoGrave && !v.situacaoInadequada

/-- Source: DL 47344/1966 [anexo] art. 1978 n.º 1, n.º 4 (vigor 1900-01-01). Whether the court may, in promotion and protection proceedings,
entrust the child for future adoption: bonds absent or seriously compromised, and one of the situations, which, save for
b), does not serve while the child lives as in `convivenciaImpeditiva`. -/
def podeConfiar (processoDePromocaoEProteccao vinculosInexistentesOuComprometidos : Bool) (c : Crianca1978) (pedido : Date)
    (v : Convivencia) : Bool :=
  processoDePromocaoEProteccao && vinculosInexistentesOuComprometidos &&
  (situacao1978 c pedido .b ||
    (!convivenciaImpeditiva v && [Situacao1978.a, .c, .d, .e].any (situacao1978 c pedido)))

/-- While the child lives with such a relative or tutor, prior consent is the only route to the entrustment. -/
theorem so_consentimento_com_familiar (c : Crianca1978) (pedido : Date) (v : Convivencia)
    (h : convivenciaImpeditiva v = true) : podeConfiar true true c pedido v = c.consentimentoPrevio := by
  simp [podeConfiar, h, situacao1978]

structure Consentimento where
  data : Date
  inequivoco : Bool
  peranteJuiz : Bool
  /-- the judge explained the meaning and effects of the act -/
  esclarecido : Bool
  /-- date of the birth if the consent is the mother's, `none` otherwise -/
  partoSeMae : Option Date

/-- Source: DL 47344/1966 [anexo] art. 1982 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Validity of the consent as to form and time: unequivocal,
before the judge, who explains it; the mother's only after six weeks from the birth. Whether adoption proceedings
have begun is irrelevant (n.º 2), so it is not an input. -/
def consentimentoValido (c : Consentimento) : Bool :=
  c.inequivoco && c.peranteJuiz && c.esclarecido && c.partoSeMae.all (fun p => !dentroDeDias p 42 c.data)

/-- Source: DL 47344/1966 [anexo] art. 1983 n.º 1 (vigor 1900-01-01). A valid consent has effect on every later day: it cannot be revoked
(`_revogacao` is ignored) and does not lapse. -/
def consentimentoEficaz (c : Consentimento) (_revogacao : Option Date) (hoje : Date) : Bool :=
  consentimentoValido c && decide (c.data ≤ hoje)

structure Seguimento where
  adopcao : Option Date
  confiancaAdministrativa : Option Date
  medidaDeConfiancaParaAdopcao : Option Date

/-- Source: DL 47344/1966 [anexo] art. 1983 n.º 2 (vigor 1900-01-01). The Ministério Público must start the appropriate civil or protection
proceedings if, within three years of the consent, there was no adoption, administrative entrustment or protection measure
of entrustment for adoption. -/
def mpDevePromover (consentimento : Date) (s : Seguimento) (hoje : Date) : Bool :=
  let fim := addYears consentimento 3
  decide (fim < hoje) &&
    [s.adopcao, s.confiancaAdministrativa, s.medidaDeConfiancaParaAdopcao].all (fun o => o.all (fun d => decide (fim < d)))

end Law.Acts.DL_47344_1966.P005
