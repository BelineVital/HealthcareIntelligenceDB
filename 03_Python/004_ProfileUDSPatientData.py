"""Healthcare Intelligence Platform | Phase 05B.1 | Read-only source profiling."""
from pathlib import Path
# Revision 1.1: Coversheet token semantics; SUP-001 through SUP-008.
from decimal import Decimal, InvalidOperation
from collections import Counter
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / '01_SourceData' / 'H80-2025.xlsx'
OUTPUT = ROOT / '06_Documentation' / 'DataQuality' / 'Patients' / 'SuppressionAware'
PRIMARY = {'Table3A': 80, 'Table3B': 157, 'Table4': 60}
SUPPLEMENTAL = [s + suffix for s in PRIMARY for suffix in ('HP','MSAW','RPH')]
KEYS = ['BHCMISID','GrantNumber']
TEXT_FIELDS = {'T4_L10a_other'}
results = []
exceptions = []
profiles = []
tokens = []
coverage = []
headers = []

def report(pid, subject, **values):
    results.append(dict(ProfileID=pid, Subject=subject, **values))
    print(pid, subject, '|', ' | '.join(f'{k}={v}' for k,v in values.items()))

def number(value):
    try:
        n = Decimal(str(value).strip())
        return n if n.is_finite() else None
    except InvalidOperation:
        return None

TOKEN_STATUS = {'-': 'NOT_ENTERED', '--': 'PATIENT_SUPPRESSED',
                '---': 'CONFIDENTIAL_SUPPRESSED', '': 'BLANK'}

def value_status(value, descriptive=False):
    token = str(value).strip()
    if token in TOKEN_STATUS:
        return TOKEN_STATUS[token]
    if descriptive:
        return 'DESCRIPTIVE'
    return 'REPORTED' if number(value) is not None else 'INVALID'

def unavailable_status(values):
    reasons = {value_status(v) for v in values} - {'REPORTED'}
    if not reasons:
        return None
    if len(reasons) > 1:
        return 'NOT_EVALUABLE_MIXED'
    return {'NOT_ENTERED': 'NOT_EVALUABLE_NOT_ENTERED',
            'PATIENT_SUPPRESSED': 'NOT_EVALUABLE_PATIENT_SUPPRESSED',
            'CONFIDENTIAL_SUPPRESSED': 'NOT_EVALUABLE_CONFIDENTIAL'}.get(
                next(iter(reasons)), 'NOT_EVALUABLE_OTHER')

REASONS = ['NOT_EVALUABLE_NOT_ENTERED', 'NOT_EVALUABLE_PATIENT_SUPPRESSED',
           'NOT_EVALUABLE_CONFIDENTIAL', 'NOT_EVALUABLE_MIXED', 'NOT_EVALUABLE_OTHER']

def reconciliation_counts(counts):
    return dict(Match=counts['MATCHED'], Mismatch=counts['MISMATCHED'],
                NotEvaluable=sum(counts[r] for r in REASONS),
                **{r: counts[r] for r in REASONS})

def read_sheet(book, name, header_rows=2, expected=None):
    raw = pd.read_excel(book, sheet_name=name, header=None, dtype=str, keep_default_na=False)
    codes = raw.iloc[0].tolist()
    if len(set(codes)) != len(codes) or any(not c.strip() for c in codes):
        raise ValueError(f'{name}: blank or duplicate field codes')
    if not set(KEYS).issubset(codes):
        raise ValueError(f'{name}: missing identifier headers')
    for i, code in enumerate(codes):
        headers.append(dict(Worksheet=name, ColumnPosition=i+1, FieldCode=code,
                            Description=raw.iloc[1,i] if header_rows==2 else ''))
    df = raw.iloc[header_rows:].copy()
    df.columns = codes
    df.insert(0,'ExcelRow',df.index+1)
    report('PAT-PROF-001',name, Rows=len(df), Columns=len(codes),
           ExpectedColumns=expected, ColumnCountMatches=expected is None or len(codes)==expected,
           HeaderRows=header_rows)
    for key in KEYS:
        df[key+'Normalized'] = df[key].str.strip()
    ids = df.BHCMISIDNormalized
    missing = (ids=='') | (df.GrantNumberNormalized=='')
    duplicate = ids.ne('') & ids.duplicated(keep=False)
    report('PAT-PROF-002',name, MissingIdentifierRows=int(missing.sum()), DuplicateBHCMISIDRows=int(duplicate.sum()))
    for _,r in df[missing|duplicate].iterrows():
        exceptions.append(dict(ProfileID='PAT-PROF-002', Worksheet=name, ExcelRow=r.ExcelRow,
                               BHCMISID=r.BHCMISID, GrantNumber=r.GrantNumber,
                               Status='Missing identifier' if not r.BHCMISIDNormalized or not r.GrantNumberNormalized else 'Duplicate BHCMISID'))
    return df

def unique_rows(df):
    ids=df.BHCMISIDNormalized
    return df[ids.ne('') & ~ids.duplicated(keep=False) & df.GrantNumberNormalized.ne('')].set_index('BHCMISIDNormalized')

def profile_fields(name, df):
    for code in df.columns:
        if code in KEYS+['ExcelRow','BHCMISIDNormalized','GrantNumberNormalized']: continue
        counts=Counter(df[code]); nums=[]; nonnumeric=0; statuses=Counter()
        for value,count in counts.items():
            vs=value_status(value, code in TEXT_FIELDS)
            statuses[vs]+=count
            n=number(value) if vs=='REPORTED' else None
            if n is None:
                nonnumeric+=count
                tokens.append(dict(Worksheet=name, FieldCode=code, SourceValue=value, Count=count,
                                   ValueType='Descriptive' if code in TEXT_FIELDS else 'Blank' if value=='' else 'Nonnumeric', ValueStatus=vs))
            else: nums.append((n,count))
        profiles.append(dict(Worksheet=name, FieldCode=code, NumericCount=sum(c for n,c in nums),
                             NonnumericCount=nonnumeric, ZeroCount=sum(c for n,c in nums if n==0),
                             NegativeCount=sum(c for n,c in nums if n<0), FractionalCount=sum(c for n,c in nums if n!=n.to_integral_value()),
                             Minimum=min((n for n,c in nums),default=None), Maximum=max((n for n,c in nums),default=None),
                             **{k: statuses[k] for k in ['REPORTED','NOT_ENTERED','PATIENT_SUPPRESSED','CONFIDENTIAL_SUPPRESSED','BLANK','INVALID','DESCRIPTIVE']}))
    report('PAT-PROF-004/005',name, ProfiledFields=len(df.columns)-5)

def total(row, fields):
    vals=[number(row[f]) for f in fields]
    return None if any(v is None for v in vals) else sum(vals,Decimal(0))

def reconcile(pid,name,df,label,parts,targets):
    missing=set(parts+targets)-set(df.columns)
    if missing: raise ValueError(f'{name} {label}: missing fields {sorted(missing)}')
    counts=Counter()
    for _,r in df.iterrows():
        status=unavailable_status([r[f] for f in parts+targets])
        a=b=None
        if status is None:
            a,b=total(r,parts),total(r,targets)
            status='MATCHED' if a==b else 'MISMATCHED'
        counts[status]+=1
        if status!='MATCHED':
            exceptions.append(dict(ProfileID=pid, Worksheet=name, Check=label, ExcelRow=r.ExcelRow,
                                   BHCMISID=r.BHCMISID, GrantNumber=r.GrantNumber, Calculated=a, Reported=b, Status=status))
    report(pid,name+' '+label, **reconciliation_counts(counts))

def main():
    if not SOURCE.is_file(): raise FileNotFoundError(SOURCE)
    with pd.ExcelFile(SOURCE,engine='openpyxl') as book:
        data={s:read_sheet(book,s,expected=w) for s,w in PRIMARY.items()}
        org=read_sheet(book,'HealthCenterInfo',header_rows=1,expected=19)
        master=unique_rows(org)
        for s,df in data.items():
            profile_fields(s,df)
            u=unique_rows(df)
            common=u.index.intersection(master.index)
            missing=master.index.difference(u.index); extra=u.index.difference(master.index)
            grants=[i for i in common if u.at[i,'GrantNumberNormalized']!=master.at[i,'GrantNumberNormalized']]
            report('PAT-PROF-003',s, UniqueEligible=len(u), MissingFromWorksheet=len(missing), Unexpected=len(extra), GrantMismatch=len(grants))
            for label,ids in [('Missing or nonunique in worksheet',missing),('Unexpected or nonunique in master',extra),('Grant mismatch',grants)]:
                for i in ids: exceptions.append(dict(ProfileID='PAT-PROF-003',Worksheet=s,BHCMISID=i,Status=label))
        a,b,c=(data[s] for s in PRIMARY)
        for sex in ('a','b'):
            reconcile('PAT-PROF-006','Table3A',a,sex,[f'T3a_L{i}_C{sex}' for i in range(1,39)],[f'T3a_L39_C{sex}'])
        # Only explicit source-defined relationships; no assumed token semantics.
        rules=[('Table4',c,'Income total',[f'T4_L{i}_Ca' for i in range(1,6)],['T4_L6_Ca'])]
        for sex in ('a','b'):
            for line,parts in [('8',['8a','8b']),('10',['10a','10b']),('12',['7','8','9','10','11'])]:
                rules.append(('Table4',c,f'Insurance {line} {sex}',[f'T4_L{i}_C{sex}' for i in parts],[f'T4_L{line}_C{sex}']))
        for col in ('a','b','c','d','e'):
            rules.append(('Table4',c,'Member months '+col,[f'T4_L13a_C{col}',f'T4_L13b_C{col}'],[f'T4_L13c_C{col}']))
        for line in ('13a','13b','13c'):
            rules.append(('Table4',c,'Member months '+line,[f'T4_L{line}_C{x}' for x in 'abcd'],[f'T4_L{line}_Ce']))
        for line in ('1','2','3','4','5','6','7','8','1a','1b','1c','1d','1e','1f','1g','2a','2b','2c','2d'):
            rules.append(('Table3B',b,'Ethnicity total '+line,[f'T3b_L{line}_Ca{i}' for i in range(1,6)],[f'T3b_L{line}_Ca']))
            rules.append(('Table3B',b,'Race total '+line,[f'T3b_L{line}_C{x}' for x in 'abc'],[f'T3b_L{line}_Cd']))
        for col in ('a1','a2','a3','a4','a5','a','b','c','d'):
            for line,parts in [('1',['1'+x for x in 'abcdefg']),('2',['2'+x for x in 'abcd']),('8',list('1234567'))]:
                rules.append(('Table3B',b,f'Race subtotal {line} {col}',[f'T3b_L{i}_C{col}' for i in parts],[f'T3b_L{line}_C{col}']))
        for s,df,label,parts,targets in rules:
            # Some race categories have no unreported-ethnicity column.
            if s=='Table3B':
                if not set(targets).issubset(df.columns):
                    continue
                parts=[f for f in parts if f in df.columns or not f.endswith('_Cc')]
            reconcile('PAT-PROF-008',s,df,label,parts,targets)
        u={s:unique_rows(df) for s,df in data.items()}
        common=u['Table3A'].index.intersection(u['Table3B'].index).intersection(u['Table4'].index)
        counts=Counter()
        for i in common:
            ra,rb,rc=(u[s].loc[i] for s in PRIMARY)
            groups=[(ra,['T3a_L39_Ca','T3a_L39_Cb']), (rb,['T3b_L8_Cd']),
                    (rc,['T4_L6_Ca']), (rc,['T4_L12_Ca','T4_L12_Cb'])]
            status=unavailable_status([r[f] for r,fields in groups for f in fields])
            if len({r.GrantNumberNormalized for r in (ra,rb,rc)})!=1:
                status='GRANT_MISMATCH'
            vals=[None]*4
            if status is None:
                vals=[total(r,fields) for r,fields in groups]
                status='MATCHED' if len(set(vals))==1 else 'MISMATCHED'
            counts[status]+=1
            if status!='MATCHED':
                exceptions.append(dict(ProfileID='PAT-PROF-007',BHCMISID=i,Status=status,
                    AgeSexTotal=vals[0],RaceEthnicityTotal=vals[1],IncomeTotal=vals[2],InsuranceTotal=vals[3]))
        report('PAT-PROF-007','Cross worksheet totals', Compared=len(common), **reconciliation_counts(counts), GrantMismatch=counts['GRANT_MISMATCH'])
        # Authoritative population: only directly disclosed Table3A totals.
        population=[total(r,['T3a_L39_Ca','T3a_L39_Cb']) for _,r in a.iterrows()]
        report('PAT-PROF-010','Authoritative Table3A population',
               Available=sum(v is not None for v in population),
               Unavailable=sum(v is None for v in population))
        for s in SUPPLEMENTAL:
            if s not in book.sheet_names:
                report('PAT-PROF-009',s,Status='Worksheet missing'); continue
            df=read_sheet(book,s)
            parent=next(p for p in PRIMARY if s.startswith(p))
            ids=set(df.BHCMISIDNormalized)-{''}; base=set(data[parent].BHCMISIDNormalized)-{''}
            report('PAT-PROF-009',s, Rows=len(df), DistinctOrganizations=len(ids), InPrimary=len(ids&base), OutsidePrimary=len(ids-base))
            for i in sorted(ids): coverage.append(dict(Worksheet=s,BHCMISID=i,InPrimary=i in base))
    OUTPUT.mkdir(parents=True,exist_ok=True)
    for name,rows in [('Summary',results),('Exceptions',exceptions),('FieldProfile',profiles),('SourceTokens',tokens),('SupplementalCoverage',coverage),('Headers',headers)]:
        pd.DataFrame(rows or [{'Status':'No records'}]).to_csv(OUTPUT/f'PAT_Profile_{name}.csv',index=False,encoding='utf-8-sig')
    print('\nProfiling complete. Review outputs:',OUTPUT)
    print('No database or source workbook modifications performed.')

if __name__=='__main__':
    main()
