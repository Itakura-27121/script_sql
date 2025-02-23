--*************************************************************
--****** オブジェクト : View [VM_店舗仕入単価設定_TMPK80用_店舗単位]
--****** 更新履歴     : Revision 24.6.14 V2A9-720 献立ソフト連携用データの出力仕様変更対応（s-1233） By 末永
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_店舗仕入単価設定_TMPK80用_店舗単位') and sysstat & 0xf = 2)
	drop view VM_店舗仕入単価設定_TMPK80用_店舗単位
GO



CREATE VIEW VM_店舗仕入単価設定_TMPK80用_店舗単位

AS

SELECT DISTINCT
       M_店舗.企業CD
     , M_企業仕入先.仕入先CD
     , M_店舗.店舗CD
     , M_企業食材.企業食材CD
     , IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.開始日, IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.開始日, IsNull(WK_店舗仕入単価設定_店舗_食材.開始日, IsNull(WK_店舗仕入単価設定_店舗_大分類.開始日, IsNull(WK_店舗仕入単価設定_店舗_仕入先.開始日, WK_店舗仕入単価設定_店舗.開始日))))) AS 開始日
     , IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.終了日, IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.終了日, IsNull(WK_店舗仕入単価設定_店舗_食材.終了日, IsNull(WK_店舗仕入単価設定_店舗_大分類.終了日, IsNull(WK_店舗仕入単価設定_店舗_仕入先.終了日, WK_店舗仕入単価設定_店舗.終了日))))) AS 終了日
     , IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.UP率  , IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.UP率  , IsNull(WK_店舗仕入単価設定_店舗_食材.UP率  , IsNull(WK_店舗仕入単価設定_店舗_大分類.UP率  , IsNull(WK_店舗仕入単価設定_店舗_仕入先.UP率  , WK_店舗仕入単価設定_店舗.UP率  ))))) AS UP率
     , IsNull(WK_店舗仕入単価設定_店舗_仕入先_食材.UP額  , IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.UP額  , IsNull(WK_店舗仕入単価設定_店舗_食材.UP額  , IsNull(WK_店舗仕入単価設定_店舗_大分類.UP額  , IsNull(WK_店舗仕入単価設定_店舗_仕入先.UP額  , WK_店舗仕入単価設定_店舗.UP額  ))))) AS UP額
  FROM M_業者企業食材 WITH(NOLOCK)
 INNER JOIN M_企業仕入先 WITH(NOLOCK)
      ON M_企業仕入先.企業CD = M_業者企業食材.企業CD
	  AND M_企業仕入先.仕入先CD = M_業者企業食材.業者CD
 INNER JOIN
       M_店舗 WITH(NOLOCK)
    ON M_業者企業食材.企業CD = M_店舗.企業CD
 INNER JOIN
       M_企業食材 WITH(NOLOCK)
    ON M_業者企業食材.企業CD = M_企業食材.企業CD
	AND M_業者企業食材.企業食材CD = M_企業食材.企業食材CD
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
       , IsNull(WK_店舗仕入単価設定_店舗_仕入先_大分類.企業CD
       , IsNull(WK_店舗仕入単価設定_店舗_食材.企業CD
       , IsNull(WK_店舗仕入単価設定_店舗_大分類.企業CD
       , IsNull(WK_店舗仕入単価設定_店舗_仕入先.企業CD
       , WK_店舗仕入単価設定_店舗.企業CD))))) Is Not Null


GO





