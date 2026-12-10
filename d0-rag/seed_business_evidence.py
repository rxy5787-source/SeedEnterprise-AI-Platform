"""Read-only retrieval for trusted Java business actor, never browser identity."""
import json
import math
from contextlib import closing
from server import database, embeddings, cosine

def retrieve(tenant, owner, department, question, *, all_categories=False):
    if type(tenant) is not int or type(owner) is not int or min(tenant,owner)<=0:
        raise ValueError("INVALID_INPUT")
    if type(department) is not int or department<=0:
        raise ValueError('INVALID_INPUT')
    if not isinstance(question,str) or not 1<=len(question)<=500:
        raise ValueError("INVALID_INPUT")
    with closing(database()) as conn:
        rows=conn.execute("""
          SELECT l.id AS library_id,d.id AS document_id,d.name,d.content_hash,
                 c.number,c.start_char,c.end_char,c.embedding,
                 substr(d.content,c.start_char+1,c.end_char-c.start_char) AS excerpt
          FROM chunk c JOIN document d ON d.id=c.document_id
          JOIN library l ON l.id=d.library_id
          LEFT JOIN library_share s ON s.library_id=l.id
          WHERE l.tenant=? AND (l.owner=? OR s.scope='TENANT' OR (s.scope='DEPARTMENT' AND s.dept_id=?)) AND (?=1 OR l.category IN ('质量检测','制度培训'))
          ORDER BY d.id,c.number LIMIT 2001
        """,(tenant,owner,department,int(all_categories))).fetchall()
    if len(rows)>2000:
        raise ValueError("RETRIEVAL_LIMIT")
    if not rows:
        return []
    vector=embeddings([question],query=True)[0]
    scored=[]
    for row in rows:
        candidate=json.loads(row["embedding"])
        if len(candidate)!=len(vector) or not all(math.isfinite(v) for v in candidate):
            continue
        score=cosine(vector,candidate)
        if score>=0.45:
            scored.append((score,row))
    result=[]
    for score,row in sorted(scored,key=lambda pair:pair[0],reverse=True)[:5]:
        result.append({"evidenceId":f'{row["document_id"]}:{row["number"]}',
                       "libraryId":str(row["library_id"]),"documentId":str(row["document_id"]),
                       "name":row["name"],"contentHash":row["content_hash"],
                       "startChar":row["start_char"],"endChar":row["end_char"],
                       "excerpt":row["excerpt"],"score":round(score,4)})
    return result

def authorize_evidence(tenant, owner, department, evidence):
    if any(type(v) is not int or v<=0 for v in (tenant,owner,department)):
        raise ValueError("INVALID_INPUT")
    if not isinstance(evidence,list) or len(evidence)>5:
        raise ValueError("INVALID_INPUT")
    with closing(database()) as conn:
        for item in evidence:
            if not isinstance(item,dict):
                return False
            library,document,digest=(item.get(k) for k in ("libraryId","documentId","contentHash"))
            if not all(isinstance(v,str) and v.isdigit() and 0<int(v)<2**63 for v in (library,document)) or not isinstance(digest,str) or len(digest)!=64:
                return False
            row=conn.execute("""
                SELECT 1 FROM document d JOIN library l ON l.id=d.library_id
                LEFT JOIN library_share s ON s.library_id=l.id
                WHERE l.tenant=? AND l.id=? AND d.id=? AND d.content_hash=?
                AND (l.owner=? OR s.scope='TENANT' OR (s.scope='DEPARTMENT' AND s.dept_id=?))
            """,(tenant,int(library),int(document),digest,owner,department)).fetchone()
            if not row:
                return False
    return True
