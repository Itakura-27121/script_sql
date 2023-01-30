/************************************************************************
 *  オブジェクト: [VG_在庫DL_企業店舗食材]
 *  備考        : 在庫ダウンロード用ビューでの利用に特化した食材情報取得ビュー
 *              : 
 * 更新履歴     : Rev 14.11.5  新規作成 鈴木
 *              : Rev 23.1.3   V2A9-398 棚卸関連機能の改修（s-1172）※先行着手分 吉村
 ************************************************************************/
if exists (select * from sysobjects where id = object_id('VG_在庫DL_企業店舗食材') and sysstat & 0xf = 2)
	drop view VG_在庫DL_企業店舗食材
GO

CREATE VIEW VG_在庫DL_企業店舗食材

AS


SELECT VM_企業店舗食材WK.企業CD
     , VM_企業店舗食材WK.企業名称
     , VM_企業店舗食材WK.店舗CD
     , CASE WHEN IsNull(M_店舗詳細.自社管理店舗CD, 0) <> 0
            THEN M_店舗詳細.自社管理店舗CD
            ELSE VM_企業店舗食材WK.店舗CD
        END AS 自社管理店舗CD
     , VM_企業店舗食材WK.店舗名称
     , VM_企業店舗食材WK.業態CD
     , VM_企業店舗食材WK.地区CD
     , Convert(Varchar, VM_企業店舗食材WK.企業食材CD) AS 企業食材CD
     , VM_企業店舗食材WK.企業食材名称
     , VM_企業店舗食材WK.半製品区分
     , VM_企業店舗食材WK.新仕入先開始日
     , M_業者企業食材.単価単位
     , 新M_業者企業食材.単価単位 新単価単位
     , VM_企業店舗食材WK.大分類CD
     , VM_企業店舗食材WK.中分類CD
     , VM_企業店舗食材WK.本部在庫単位
     , VM_企業店舗食材WK.ロス管理対象区分
     , M_業者企業食材.消費税区分         AS 旧旧消費税区分
     , M_業者企業食材.新消費税区分       AS 旧新消費税区分
     , M_業者企業食材.新消費税区分開始日 AS 旧新消費税区分開始日
     , M_業者企業食材.消費税率区分       AS 旧消費税率区分
     , 新M_業者企業食材.消費税区分         AS 新旧消費税区分
     , 新M_業者企業食材.新消費税区分       AS 新新消費税区分
     , 新M_業者企業食材.新消費税区分開始日 AS 新新消費税区分開始日
     , 新M_業者企業食材.消費税率区分       AS 新消費税率区分
     , M_企業仕入先.消費税端数処理区分   AS 旧消費税端数処理区分
     , 新M_企業仕入先.消費税端数処理区分 AS 新消費税端数処理区分
  FROM (SELECT VM_企業店舗食材TMP.* 
          FROM (SELECT M_店舗.企業CD
                    , M_企業.企業名称
                    , M_店舗.店舗CD
                    , M_店舗.店舗名称
                    , M_店舗.地区CD
                    , M_店舗.業態CD
                    , M_企業食材.企業食材CD
                    , M_企業食材.企業食材名称
                    , M_企業食材.半製品区分
                    , CASE WHEN M_食材店舗単価.新仕入先開始日 IS NOT NULL THEN M_食材店舗単価.新仕入先開始日
                           WHEN M_食材店舗単価.新仕入先開始日 IS NULL AND M_食材地区単価.新仕入先開始日 IS NOT NULL THEN M_食材地区単価.新仕入先開始日
                           ELSE M_企業食材.新仕入先開始日
                       END 新仕入先開始日
                    , CASE WHEN M_食材店舗単価.新仕入先開始日 IS NOT NULL THEN M_食材店舗単価.旧食材ID
                           WHEN M_食材店舗単価.新仕入先開始日 IS NULL AND M_食材地区単価.旧食材ID IS NOT NULL THEN M_食材地区単価.旧食材ID
                           ELSE M_企業食材.旧食材ID
                       END 旧食材ID
                    , CASE WHEN M_食材店舗単価.新仕入先開始日 IS NOT NULL THEN M_食材店舗単価.新食材ID
                           WHEN M_食材店舗単価.新仕入先開始日 IS NULL AND M_食材地区単価.新食材ID IS NOT NULL THEN M_食材地区単価.新食材ID
                           ELSE M_企業食材.新食材ID
                       END 新食材ID
                    , M_企業食材.大分類CD
                    , M_企業食材.中分類CD
                    , CASE WHEN M_企業食材.配送区分=1 THEN IsNull(M_配送店舗設定.配送部門CD,0) ELSE M_企業食材.配送部門CD END 配送部門CD
                    , M_企業食材.本部配送ﾊﾟﾀｰﾝCD
                    , M_企業食材.本部在庫単位
                    , M_企業食材.ロス管理対象区分
                 FROM M_店舗 WITH(NOLOCK)
                INNER JOIN
                      M_企業食材 WITH(NOLOCK)
                   ON M_企業食材.企業CD = M_店舗.企業CD
                 LEFT JOIN
                      M_食材地区単価 WITH(NOLOCK)
                   ON M_食材地区単価.企業CD = M_店舗.企業CD
                  AND M_食材地区単価.地区CD = M_店舗.地区CD
                  AND M_食材地区単価.企業食材CD = M_企業食材.企業食材CD
                 LEFT JOIN
                      M_食材店舗単価 WITH(NOLOCK)
                   ON M_食材店舗単価.企業CD = M_店舗.企業CD
                  AND M_食材店舗単価.店舗CD = M_店舗.店舗CD
                  AND M_食材店舗単価.企業食材CD = M_企業食材.企業食材CD
                 LEFT JOIN
                      M_配送店舗設定 WITH(NOLOCK)
                   ON M_配送店舗設定.企業CD = M_店舗.企業CD
                  AND M_配送店舗設定.店舗CD = M_店舗.店舗CD
                INNER JOIN
                      M_企業 WITH(NOLOCK)
                   ON M_企業.企業CD = M_店舗.企業CD
                 LEFT JOIN
                      M_店舗別食材終了日設定
                   ON M_店舗別食材終了日設定.企業CD = M_店舗.企業CD
                  AND M_店舗別食材終了日設定.店舗CD = M_店舗.店舗CD
                  AND M_店舗別食材終了日設定.企業食材CD = M_企業食材.企業食材CD
               ) AS VM_企業店舗食材TMP
          LEFT JOIN
               (SELECT * FROM M_使用食材選択 WITH(NOLOCK) WHERE 区分=0) WK_業態食材
            ON WK_業態食材.企業CD     = VM_企業店舗食材TMP.企業CD
           AND WK_業態食材.KeyCD      = VM_企業店舗食材TMP.業態CD
           AND WK_業態食材.企業食材CD = VM_企業店舗食材TMP.企業食材CD
          LEFT JOIN
               (SELECT * FROM M_使用食材選択 WITH(NOLOCK) WHERE 区分=1) WK_店舗食材
            ON WK_店舗食材.企業CD = VM_企業店舗食材TMP.企業CD
           AND WK_店舗食材.KeyCD = VM_企業店舗食材TMP.店舗CD
           AND WK_店舗食材.企業食材CD = VM_企業店舗食材TMP.企業食材CD
         WHERE WK_業態食材.企業食材CD IS NULL
           AND WK_店舗食材.企業食材CD IS NULL
       ) AS VM_企業店舗食材WK
  LEFT JOIN
       M_店舗詳細 WITH(NOLOCK)
    ON M_店舗詳細.企業CD = VM_企業店舗食材WK.企業CD
   AND M_店舗詳細.店舗CD = VM_企業店舗食材WK.店舗CD
  LEFT JOIN
       (SELECT M_業者企業食材.*
             , M_店舗仕入先選択.店舗CD
             , isnull(M_店舗仕入先選択.取引終了日, '9999/99/99') AS 取引終了日
          FROM M_業者企業食材 WITH(NOLOCK)
         INNER JOIN
               M_店舗仕入先選択 WITH(NOLOCK)
            ON M_店舗仕入先選択.企業CD = M_業者企業食材.企業CD
           AND M_店舗仕入先選択.仕入先CD = M_業者企業食材.業者CD
       ) M_業者企業食材
    ON M_業者企業食材.食材ID = VM_企業店舗食材WK.旧食材ID 
   AND M_業者企業食材.企業CD = VM_企業店舗食材WK.企業CD
   AND M_業者企業食材.店舗CD = CASE WHEN VM_企業店舗食材WK.配送部門CD<>0 THEN VM_企業店舗食材WK.配送部門CD ELSE VM_企業店舗食材WK.店舗CD END
  LEFT JOIN
       (SELECT M_業者企業食材.*
             , M_店舗仕入先選択.店舗CD
             , isnull(M_店舗仕入先選択.取引終了日, '9999/99/99') AS 取引終了日
          FROM M_業者企業食材 WITH(NOLOCK)
         INNER JOIN
               M_店舗仕入先選択
            ON M_店舗仕入先選択.企業CD = M_業者企業食材.企業CD
           AND M_店舗仕入先選択.仕入先CD = M_業者企業食材.業者CD
       ) 新M_業者企業食材
    ON 新M_業者企業食材.食材ID = VM_企業店舗食材WK.新食材ID
   AND 新M_業者企業食材.企業CD = VM_企業店舗食材WK.企業CD
   AND 新M_業者企業食材.店舗CD = CASE WHEN VM_企業店舗食材WK.配送部門CD<>0
                                      THEN VM_企業店舗食材WK.配送部門CD
                                      ELSE VM_企業店舗食材WK.店舗CD
                                  END 
   AND IsNull(VM_企業店舗食材WK.新食材ID,0)<>0
  LEFT JOIN
       M_企業仕入先 WITH(NOLOCK)
    ON M_企業仕入先.企業CD = VM_企業店舗食材WK.企業CD
   AND M_企業仕入先.仕入先CD = M_業者企業食材.業者CD
  LEFT JOIN
       M_企業仕入先 AS 新M_企業仕入先 WITH(NOLOCK)
    ON 新M_企業仕入先.企業CD = VM_企業店舗食材WK.企業CD
   AND 新M_企業仕入先.仕入先CD = 新M_業者企業食材.業者CD
 WHERE (   (VM_企業店舗食材WK.半製品区分=0 AND NOT(M_業者企業食材.業者CD IS NULL AND 新M_業者企業食材.業者CD IS NULL)) 
        OR VM_企業店舗食材WK.半製品区分=1)




GO

