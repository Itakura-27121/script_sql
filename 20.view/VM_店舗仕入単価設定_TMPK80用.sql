--*************************************************************
--****** オブジェクト : View [VM_店舗仕入単価設定_TMPK80用]
--****** 更新履歴     : Revision 23.11.28 V2A9-720 献立ソフト連携用データの出力仕様変更対応（s-1233） By 森口
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_店舗仕入単価設定_TMPK80用') and sysstat & 0xf = 2)
	drop view VM_店舗仕入単価設定_TMPK80用
GO



CREATE VIEW VM_店舗仕入単価設定_TMPK80用

AS

SELECT DISTINCT
       M_店舗.企業CD
     , M_企業仕入先.仕入先CD
     , M_店舗.店舗CD
     , M_企業食材.企業食材CD
     , IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.開始日, IsNull(WK_店舗仕入単価設定_FC_仕入先_食材.開始日, IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.開始日, IsNull(WK_店舗仕入単価設定_FC_仕入先_大分類.開始日, IsNull(WK_店舗仕入単価設定_店舗_食材.開始日, IsNull(WK_店舗仕入単価設定_FC_食材.開始日, IsNull(WK_店舗仕入単価設定_店舗_大分類.開始日, IsNull(WK_店舗仕入単価設定_FC_大分類.開始日, IsNull(WK_店舗仕入単価設定_店舗_仕入先.開始日, IsNull(WK_店舗仕入単価設定_FC_仕入先.開始日, IsNull(WK_店舗仕入単価設定_店舗.開始日, WK_店舗仕入単価設定_FC.開始日))))))))))) AS 開始日
     , IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.終了日, IsNull(WK_店舗仕入単価設定_FC_仕入先_食材.終了日, IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.終了日, IsNull(WK_店舗仕入単価設定_FC_仕入先_大分類.終了日, IsNull(WK_店舗仕入単価設定_店舗_食材.終了日, IsNull(WK_店舗仕入単価設定_FC_食材.終了日, IsNull(WK_店舗仕入単価設定_店舗_大分類.終了日, IsNull(WK_店舗仕入単価設定_FC_大分類.終了日, IsNull(WK_店舗仕入単価設定_店舗_仕入先.終了日, IsNull(WK_店舗仕入単価設定_FC_仕入先.終了日, IsNull(WK_店舗仕入単価設定_店舗.終了日, WK_店舗仕入単価設定_FC.終了日))))))))))) AS 終了日
     , IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.UP率  , IsNull(WK_店舗仕入単価設定_FC_仕入先_食材.UP率  , IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.UP率  , IsNull(WK_店舗仕入単価設定_FC_仕入先_大分類.UP率  , IsNull(WK_店舗仕入単価設定_店舗_食材.UP率  , IsNull(WK_店舗仕入単価設定_FC_食材.UP率  , IsNull(WK_店舗仕入単価設定_店舗_大分類.UP率  , IsNull(WK_店舗仕入単価設定_FC_大分類.UP率  , IsNull(WK_店舗仕入単価設定_店舗_仕入先.UP率  , IsNull(WK_店舗仕入単価設定_FC_仕入先.UP率  , IsNull(WK_店舗仕入単価設定_店舗.UP率  , WK_店舗仕入単価設定_FC.UP率  ))))))))))) AS UP率
     , IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.UP額  , IsNull(WK_店舗仕入単価設定_FC_仕入先_食材.UP額  , IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.UP額  , IsNull(WK_店舗仕入単価設定_FC_仕入先_大分類.UP額  , IsNull(WK_店舗仕入単価設定_店舗_食材.UP額  , IsNull(WK_店舗仕入単価設定_FC_食材.UP額  , IsNull(WK_店舗仕入単価設定_店舗_大分類.UP額  , IsNull(WK_店舗仕入単価設定_FC_大分類.UP額  , IsNull(WK_店舗仕入単価設定_店舗_仕入先.UP額  , IsNull(WK_店舗仕入単価設定_FC_仕入先.UP額  , IsNull(WK_店舗仕入単価設定_店舗.UP額  , WK_店舗仕入単価設定_FC.UP額  ))))))))))) AS UP額
     , CASE WHEN WK_店舗仕入単価設定_FC.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_FC_大分類.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_FC_食材.店舗CD IS NOT NULL THEN 1 
	 ELSE 0 END END END AS 店舗価格マスタ_FC指定
     , CASE WHEN WK_店舗仕入単価設定_FC_仕入先.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_FC_仕入先_大分類.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_FC_仕入先_食材.店舗CD IS NOT NULL THEN 1 
	 ELSE 0 END END END AS 店舗価格マスタ_仕入先指定
     , CASE WHEN WK_店舗仕入単価設定_店舗.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_店舗_仕入先.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_店舗_大分類.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_店舗_食材.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_店舗_仕入先_大分類.店舗CD IS NOT NULL THEN 1 
	 ELSE CASE WHEN WK_店舗仕入単価設定_店舗_仕入先_食材.店舗CD IS NOT NULL THEN 1 
	 ELSE 0 END END END END END END AS 店舗価格マスタ_店舗指定
  FROM M_企業仕入先
 INNER JOIN
       M_店舗
    ON M_企業仕入先.企業CD = M_店舗.企業CD
 INNER JOIN
       M_企業食材
    ON M_店舗.企業CD = M_企業食材.企業CD
  /* FC 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD <> 0
           AND M_店舗仕入単価設定.店舗CD        = 0
           AND M_店舗仕入単価設定.仕入先CD      = 0
           AND M_店舗仕入単価設定.大分類CD      = 0
           AND M_店舗仕入単価設定.企業食材CD    = ''
       ) WK_店舗仕入単価設定_FC
    ON M_店舗.企業CD       = WK_店舗仕入単価設定_FC.企業CD
   AND M_店舗.FCｵｰﾅｰ企業CD = WK_店舗仕入単価設定_FC.FCｵｰﾅｰ企業CD
  /* 店舗 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD  = 0
           AND M_店舗仕入単価設定.店舗CD       <> 0
           AND M_店舗仕入単価設定.仕入先CD      = 0
           AND M_店舗仕入単価設定.大分類CD      = 0
           AND M_店舗仕入単価設定.企業食材CD    = ''
       ) WK_店舗仕入単価設定_店舗
    ON M_店舗.企業CD = WK_店舗仕入単価設定_店舗.企業CD
   AND M_店舗.店舗CD = WK_店舗仕入単価設定_店舗.店舗CD
  /* FC + 仕入先 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD <> 0
           AND M_店舗仕入単価設定.店舗CD        = 0
           AND M_店舗仕入単価設定.仕入先CD     <> 0
           AND M_店舗仕入単価設定.大分類CD      = 0
           AND M_店舗仕入単価設定.企業食材CD    = ''
       ) WK_店舗仕入単価設定_FC_仕入先
    ON M_店舗.企業CD         = WK_店舗仕入単価設定_FC_仕入先.企業CD
   AND M_店舗.FCｵｰﾅｰ企業CD   = WK_店舗仕入単価設定_FC_仕入先.FCｵｰﾅｰ企業CD
   AND M_企業仕入先.仕入先CD = WK_店舗仕入単価設定_FC_仕入先.仕入先CD
  /* 店舗 + 仕入先 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD  = 0
           AND M_店舗仕入単価設定.店舗CD       <> 0
           AND M_店舗仕入単価設定.仕入先CD     <> 0
           AND M_店舗仕入単価設定.大分類CD      = 0
           AND M_店舗仕入単価設定.企業食材CD    = ''
       ) WK_店舗仕入単価設定_店舗_仕入先
    ON M_店舗.企業CD         = WK_店舗仕入単価設定_店舗_仕入先.企業CD
   AND M_店舗.店舗CD         = WK_店舗仕入単価設定_店舗_仕入先.店舗CD
   AND M_企業仕入先.仕入先CD = WK_店舗仕入単価設定_店舗_仕入先.仕入先CD
  /* FC + 大分類 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD <> 0
           AND M_店舗仕入単価設定.店舗CD        = 0
           AND M_店舗仕入単価設定.仕入先CD      = 0
           AND M_店舗仕入単価設定.大分類CD     <> 0
           AND M_店舗仕入単価設定.企業食材CD    = ''
       ) WK_店舗仕入単価設定_FC_大分類
    ON M_店舗.企業CD       = WK_店舗仕入単価設定_FC_大分類.企業CD
   AND M_店舗.FCｵｰﾅｰ企業CD = WK_店舗仕入単価設定_FC_大分類.FCｵｰﾅｰ企業CD
   AND M_企業食材.大分類CD = WK_店舗仕入単価設定_FC_大分類.大分類CD
  /* 店舗 + 大分類 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD  = 0
           AND M_店舗仕入単価設定.店舗CD       <> 0
           AND M_店舗仕入単価設定.仕入先CD      = 0
           AND M_店舗仕入単価設定.大分類CD     <> 0
           AND M_店舗仕入単価設定.企業食材CD    = ''
       ) WK_店舗仕入単価設定_店舗_大分類
    ON M_店舗.企業CD       = WK_店舗仕入単価設定_店舗_大分類.企業CD
   AND M_店舗.店舗CD       = WK_店舗仕入単価設定_店舗_大分類.店舗CD
   AND M_企業食材.大分類CD = WK_店舗仕入単価設定_店舗_大分類.大分類CD
  /* FC + 食材 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD <> 0
           AND M_店舗仕入単価設定.店舗CD        = 0
           AND M_店舗仕入単価設定.仕入先CD      = 0
           AND M_店舗仕入単価設定.大分類CD      = 0
           AND M_店舗仕入単価設定.企業食材CD   <> ''
       ) WK_店舗仕入単価設定_FC_食材
    ON M_店舗.企業CD         = WK_店舗仕入単価設定_FC_食材.企業CD
   AND M_店舗.FCｵｰﾅｰ企業CD   = WK_店舗仕入単価設定_FC_食材.FCｵｰﾅｰ企業CD
   AND M_企業食材.企業食材CD = WK_店舗仕入単価設定_FC_食材.企業食材CD
  /* 店舗 + 食材 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD  = 0
           AND M_店舗仕入単価設定.店舗CD       <> 0
           AND M_店舗仕入単価設定.仕入先CD      = 0
           AND M_店舗仕入単価設定.大分類CD      = 0
           AND M_店舗仕入単価設定.企業食材CD   <> ''
       ) WK_店舗仕入単価設定_店舗_食材
    ON M_店舗.企業CD         = WK_店舗仕入単価設定_店舗_食材.企業CD
   AND M_店舗.店舗CD         = WK_店舗仕入単価設定_店舗_食材.店舗CD
   AND M_企業食材.企業食材CD = WK_店舗仕入単価設定_店舗_食材.企業食材CD
  /* FC + 仕入先 + 大分類 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD <> 0
           AND M_店舗仕入単価設定.店舗CD        = 0
           AND M_店舗仕入単価設定.仕入先CD     <> 0
           AND M_店舗仕入単価設定.大分類CD     <> 0
           AND M_店舗仕入単価設定.企業食材CD    = ''
       ) WK_店舗仕入単価設定_FC_仕入先_大分類
    ON M_店舗.企業CD         = WK_店舗仕入単価設定_FC_仕入先_大分類.企業CD
   AND M_店舗.FCｵｰﾅｰ企業CD   = WK_店舗仕入単価設定_FC_仕入先_大分類.FCｵｰﾅｰ企業CD
   AND M_企業仕入先.仕入先CD = WK_店舗仕入単価設定_FC_仕入先_大分類.仕入先CD
   AND M_企業食材.大分類CD   = WK_店舗仕入単価設定_FC_仕入先_大分類.大分類CD
  /* 店舗 + 仕入先 + 大分類 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD  = 0
           AND M_店舗仕入単価設定.店舗CD       <> 0
           AND M_店舗仕入単価設定.仕入先CD     <> 0
           AND M_店舗仕入単価設定.大分類CD     <> 0
           AND M_店舗仕入単価設定.企業食材CD    = ''
       ) WK_店舗仕入単価設定_店舗_仕入先_大分類
    ON M_店舗.企業CD         = WK_店舗仕入単価設定_店舗_仕入先_大分類.企業CD
   AND M_店舗.店舗CD         = WK_店舗仕入単価設定_店舗_仕入先_大分類.店舗CD
   AND M_企業仕入先.仕入先CD = WK_店舗仕入単価設定_店舗_仕入先_大分類.仕入先CD
   AND M_企業食材.大分類CD   = WK_店舗仕入単価設定_店舗_仕入先_大分類.大分類CD
  /* FC + 仕入先 + 食材 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD <> 0
           AND M_店舗仕入単価設定.店舗CD        = 0
           AND M_店舗仕入単価設定.仕入先CD     <> 0
           AND M_店舗仕入単価設定.大分類CD      = 0
           AND M_店舗仕入単価設定.企業食材CD   <> ''
       ) WK_店舗仕入単価設定_FC_仕入先_食材
    ON M_店舗.企業CD         = WK_店舗仕入単価設定_FC_仕入先_食材.企業CD
   AND M_店舗.FCｵｰﾅｰ企業CD   = WK_店舗仕入単価設定_FC_仕入先_食材.FCｵｰﾅｰ企業CD
   AND M_企業仕入先.仕入先CD = WK_店舗仕入単価設定_FC_仕入先_食材.仕入先CD
   AND M_企業食材.企業食材CD = WK_店舗仕入単価設定_FC_仕入先_食材.企業食材CD
  /* 店舗 + 仕入先 + 食材 指定 */
  LEFT JOIN
       (SELECT *
          FROM M_店舗仕入単価設定
         WHERE M_店舗仕入単価設定.FCｵｰﾅｰ企業CD  = 0
           AND M_店舗仕入単価設定.店舗CD       <> 0
           AND M_店舗仕入単価設定.仕入先CD     <> 0
           AND M_店舗仕入単価設定.大分類CD      = 0
           AND M_店舗仕入単価設定.企業食材CD   <> ''
       ) WK_店舗仕入単価設定_店舗_仕入先_食材
    ON M_店舗.企業CD         = WK_店舗仕入単価設定_店舗_仕入先_食材.企業CD
   AND M_店舗.店舗CD         = WK_店舗仕入単価設定_店舗_仕入先_食材.店舗CD
   AND M_企業仕入先.仕入先CD = WK_店舗仕入単価設定_店舗_仕入先_食材.仕入先CD
   AND M_企業食材.企業食材CD = WK_店舗仕入単価設定_店舗_仕入先_食材.企業食材CD
 WHERE M_企業仕入先.店舗仕入単価設定区分 <> 0
   AND IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.企業CD
       , IsNull(WK_店舗仕入単価設定_FC_仕入先_食材.企業CD
       , IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.企業CD
       , IsNull(WK_店舗仕入単価設定_FC_仕入先_大分類.企業CD
       , IsNull(WK_店舗仕入単価設定_店舗_食材.企業CD
       , IsNull(WK_店舗仕入単価設定_FC_食材.企業CD
       , IsNull(WK_店舗仕入単価設定_店舗_大分類.企業CD
       , IsNull(WK_店舗仕入単価設定_FC_大分類.企業CD
       , IsNull(WK_店舗仕入単価設定_店舗_仕入先.企業CD
       , IsNull(WK_店舗仕入単価設定_FC_仕入先.企業CD
       , IsNull(WK_店舗仕入単価設定_店舗.企業CD
       , WK_店舗仕入単価設定_FC.企業CD))))))))))) Is Not Null


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO




