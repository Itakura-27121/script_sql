SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP TRIGGER TR_売上伝票ｻﾌﾞHF更新
GO
CREATE TRIGGER TR_売上伝票ｻﾌﾞHF更新
ON S_売上伝票ｻﾌﾞHF
FOR INSERT,UPDATE
AS
/************************************************************************
 * オブジェクト: TR_売上伝票ｻﾌﾞHF更新
 * 機能概要  : S_売上伝票ｻﾌﾞHF更新時の出荷情報引落対象のデータ作成
 * 備考    : 
 * 更新履歴  : Rev.18.5.28 No.18_026 理論在庫確認機能開発の件(s-849) 新規作成 by tamura
 ************************************************************************/

DECLARE @numKigyoCode    numeric(8, 0)  /* 企業CD */

  SET @numKigyoCode = Null
  
  --登録された企業CD、企業伝票番号を取得
  SELECT
     @numKigyoCode = INSERTED.企業CD
   FROM INSERTED
   LEFT JOIN S_売上伝票HF
    ON INSERTED.企業CD = S_売上伝票HF.企業CD
   AND INSERTED.企業伝票番号 = S_売上伝票HF.企業伝票番号
  INNER JOIN M_中間企業管理
    ON S_売上伝票HF.仕入先CD = M_中間企業管理.仕入先CD
   AND S_売上伝票HF.仕入先営業所CD = M_中間企業管理.仕入先営業所CD
   
  IF @numKigyoCode IS NOT NULL
  BEGIN
    DELETE FROM G_出荷情報引落対象F
     WHERE EXISTS 
        (SELECT 企業CD, 企業伝票番号 FROM INSERTED
         WHERE INSERTED.企業CD = G_出荷情報引落対象F.企業CD
          AND INSERTED.企業伝票番号 = G_出荷情報引落対象F.企業伝票番号)
    
    INSERT INTO G_出荷情報引落対象F
      (企業CD
      ,企業伝票番号
      ,仕入先CD
      ,仕入先営業所CD
      ,対象日
      ,行番号
      ,業者食材CD
      ,出荷数量
      ,更新日付
      )
    SELECT
       INSERTED.企業CD
      ,INSERTED.企業伝票番号
      ,S_売上伝票HF.仕入先CD
      ,S_売上伝票HF.仕入先営業所CD
      ,CASE WHEN ISNULL(INSERTED.ﾋﾟｯｷﾝｸﾞ日,'') = '' THEN S_売上伝票HF.売上日 ELSE INSERTED.ﾋﾟｯｷﾝｸﾞ日 END AS 対象日
      ,S_売上伝票MF.行番号
      ,S_売上伝票MF.業者食材CD
      ,CASE WHEN S_売上伝票HF.伝票区分=1 THEN (-1) * S_売上伝票MF.出荷数量 ELSE S_売上伝票MF.出荷数量 END AS 出荷数量
      ,REPLACE(CONVERT(varchar,GETDATE(),120),'-','/') AS 更新日付
    FROM INSERTED
    LEFT JOIN S_売上伝票HF
     ON INSERTED.企業CD = S_売上伝票HF.企業CD
     AND INSERTED.企業伝票番号 = S_売上伝票HF.企業伝票番号
    LEFT JOIN S_売上伝票MF
     ON INSERTED.企業CD = S_売上伝票MF.企業CD
     AND INSERTED.企業伝票番号 = S_売上伝票MF.企業伝票番号
    INNER JOIN M_中間企業管理
     ON S_売上伝票HF.仕入先CD = M_中間企業管理.仕入先CD
     AND S_売上伝票HF.仕入先営業所CD = M_中間企業管理.仕入先営業所CD
  END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO