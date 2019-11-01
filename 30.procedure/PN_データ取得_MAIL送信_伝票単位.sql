if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PN_データ取得_MAIL送信_伝票単位]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PN_データ取得_MAIL送信_伝票単位]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE [dbo].[PN_データ取得_MAIL送信_伝票単位]
     @varSessionId varchar(20)      /* SESSIONID */
    ,@varCreateDate varchar(19)     /* 作成日時 */
    ,@varServerName varchar(20)     /* サーバー名 */
    ,@numThreadIndex numeric(6,0)   /* スレッドINDEX */
    ,@numHacchuMotoShiiresakiCode numeric(8,0)              /* 発注元仕入先CD */
    ,@varHacchuMotoShiiresakiKaikakeDenpyoNo varchar(13)    /* 発注元仕入先買掛伝票番号 */
    ,@varNouhinbiWhenCreatingDenpyo varchar(10)             /* 伝票作成時納品日 */
    ,@numSendToKigyoKubun numeric(1,0)                      /* 送信先企業区分 */
    ,@numSendToKigyoCode numeric(8,0)                       /* 送信先企業CD */
    ,@numSendToTenpoCode numeric(4,0)                       /* 送信先店舗CD */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PN_データ取得_MAIL送信_伝票単位
 * 機能概要     : 仕入先発注のメール送信用テキストファイル作成用データを取得するプロシージャ（伝票単位）
 * 引数         : varSessionId                           : SESSIONID
 *              : varCreateDate                          : 作成日時
 *              : varServerName                          : サーバー名
 *              : numThreadIndex                         : スレッドINDEX
 *              : numHacchuMotoShiiresakiCode            : 発注元仕入先CD
 *              : varHacchuMotoShiiresakiKaikakeDenpyoNo : 発注元仕入先買掛伝票番号
 *              : varNouhinbiWhenCreatingDenpyo          : 伝票作成時納品日
 *              : numSendToKigyoKubun                    : 送信先企業区分
 *              : numSendToKigyoCode                     : 送信先企業CD
 *              : numSendToTenpoCode                     : 送信先店舗CD
 * 戻値         : 取得レコード
 * 備考         : 仕入先受発注情報送信バッチ(TNP030)のメール送信データ取得にて利用している
 *              :   ⇒【01】 件名～【05】 送信元メールアドレス まではバッチでべた書きで受け取っているので順番の変更は不可
 *              :   ⇒"メールテンプレートの置換番号"と"SELECTの列番号-1"を一致させること（バッチ内でString.Formatにて置換を行っているため）
 * 更新履歴     : Rev 13.5.8 新規作成 by 鈴木
 *              : Rev 14.8.5 受注確定書一括送信対応 by 鈴木
 *              : Rev 16.1.20 伝票区分=2(返品)のマイナス対応 by 末永
 ************************************************************************/

SELECT TOP 1
     --【01】 件名
       CASE WHEN WK_MAIN.再送信フラグ = 0
            --▼初回送信の場合▼ ⇒ 先頭に追記無し
            THEN ''
            --▼再送信の場合▼ ⇒ 先頭に"【再送】"を追記
            ELSE '【再送】'
        END 
        +
       '発注の件'
        +
       CASE WHEN @varHacchuMotoShiiresakiKaikakeDenpyoNo = ''
            --▼伝票番号指定無しの場合▼
            THEN CASE WHEN IsNull(WK_MAIN.発注元受信伝票番号, '') <> ''
                      --▽発注元受信伝票番号が存在する場合▽ ⇒ 発注元受信伝票番号を表示
                      THEN '(発注No.' + WK_MAIN.発注元受信伝票番号 + ')'
                      --▽上記以外の場合▽ ⇒ 表示しない
                      ELSE ''
                  END 
            --▼上記以外の場合▼
            ELSE '(発注No.'
                  +
                 CASE WHEN WK_MAIN.送信内容区分 = 2 AND IsNull(WK_MAIN.発注元受信伝票番号, '') <> ''
                      --▽受注確定書かつ発注元受信伝票番号が存在する場合▽ ⇒ 発注元受信伝票番号を表示
                      THEN WK_MAIN.発注元受信伝票番号
                      --▽上記以外の場合▽ ⇒ 発注元買掛伝票番号を表示
                      ELSE @varHacchuMotoShiiresakiKaikakeDenpyoNo
                  END
                  +
                 ')'
       END
		+
	   CASE WHEN WK_MAIN.伝票区分 = 2 
			--▼返品伝票の場合▼
			THEN '(返品)'
			--▼上記以外の場合▼
			ELSE ''
       END AS 件名
       
     --【02】 送信先メールアドレス
     , WK_MAIN.送信先 AS 送信先メールアドレス
     
     --【03】 送信先メールアドレス（CC）
     , '' AS 送信先メールアドレス_CC
     
     --【04】 送信元メールアドレス（BCC）
     , '' AS 送信先メールアドレス_BCC
     
     --【05】 送信元メールアドレス
     , M_送信元情報_営業所マスタ.ASP担当窓口ﾒｰﾙｱﾄﾞﾚｽ AS 送信元メールアドレス
     
     --【06】 送信先名称
     , CASE WK_MAIN.送信先区分
            --▼送信先が『発注先』の場合▼ ⇒ 発注先のマスタ情報を表示
            WHEN 1 THEN CASE WHEN IsNull(M_発注先情報_自社管理情報.宛先表示名称, '') <> '' THEN M_発注先情報_自社管理情報.宛先表示名称 ELSE M_発注先情報_仕入先マスタ.仕入先名称 + ' ' +M_発注先情報_営業所マスタ.営業所名称 END
            --▼送信先が『中帳合』の場合▼ ⇒ 中帳合のマスタ情報を表示
            WHEN 3 THEN CASE WHEN IsNull(M_中帳合情報_自社管理情報.宛先表示名称, '') <> '' THEN M_中帳合情報_自社管理情報.宛先表示名称 ELSE M_中帳合情報_仕入先マスタ.仕入先名称 + ' ' +M_中帳合情報_営業所マスタ.営業所名称 END
            --▼送信先が『納品先』の場合▼ ⇒ 納品先のマスタ情報を表示
            WHEN 4 THEN CASE WHEN M_納品先情報_企業マスタ.FAX番号 = M_納品先情報_店舗マスタ.FAX番号
                             --▽納品先企業と店舗マスタのFAX番号が同じ場合▽ ⇒ 納品先企業の名称を表示
                             THEN M_納品先情報_企業マスタ.企業名称
                             --▽納品先企業と店舗マスタのFAX番号が違う場合▽ ⇒ 納品先店舗の名称を表示
                             ELSE CASE WHEN IsNull(M_納品先情報_自社管理情報.宛先表示名称, '') <> '' THEN M_納品先情報_自社管理情報.宛先表示名称 ELSE M_納品先情報_企業マスタ.企業名称     + ' ' + M_納品先情報_店舗マスタ.店舗名称 END
                         END 
        END AS 送信先名称
     
     --【07】 送信元名称
     , M_送信元情報_仕入先マスタ.仕入先名称 + ' ' + M_送信元情報_営業所マスタ.営業所名称 AS 送信元名称
     
     --【08】本文
     , CASE WHEN WK_MAIN.送信内容区分 = 1
            THEN   'この度は下記の通りご注文申し上げますので、' + NCHAR(13) + NCHAR(10)
                 + 'ご手配のほどよろしくお願い申し上げます。'
            ELSE   'この度はご注文を頂きありがとうございます。' + NCHAR(13) + NCHAR(10)
                 + '下記の通り受注を確定致しますので、' + NCHAR(13) + NCHAR(10)
                 + 'ご確認のほどよろしくお願い申し上げます。'
        END AS 本文
     
     --【09】 伝票番号
     , CASE WHEN @varHacchuMotoShiiresakiKaikakeDenpyoNo = '' AND IsNull(WK_MAIN.発注元受信伝票番号, '') = ''
            THEN ''
            ELSE NCHAR(13) + NCHAR(10) + '■発注No■'
        END 
        + NCHAR(13) + NCHAR(10) + 
       CASE WHEN WK_MAIN.送信内容区分 = 1
            --▼発注書の場合▼ ⇒ 発注元買掛伝票番号を表示
            THEN @varHacchuMotoShiiresakiKaikakeDenpyoNo
            --▼受注確定書の場合▼
            ELSE CASE WHEN IsNull(WK_MAIN.発注元受信伝票番号, '') <> ''
                      THEN WK_MAIN.発注元受信伝票番号
                      ELSE @varHacchuMotoShiiresakiKaikakeDenpyoNo
                  END 
        END AS 伝票番号
     
     --【10】 納品日
     , CASE WHEN WK_MAIN.発注書納品備考 <> ''
            --▼発注書納品備考が存在する場合▼ ⇒ 納品日 + 改行 + 発注書納品備考を表示
            THEN WK_MAIN.納品日 + NCHAR(13) + NCHAR(10) + WK_MAIN.発注書納品備考
            --▼上記以外の場合▼ ⇒ 納品日のみ表示
            ELSE WK_MAIN.納品日
        END AS 納品日
     
     --【11】納品先名
     , CASE WHEN IsNull(M_納品先情報_自社管理情報.宛先表示名称, '') <> ''
            THEN M_納品先情報_自社管理情報.宛先表示名称
            ELSE M_納品先情報_企業マスタ.企業名称 + ' ' +M_納品先情報_店舗マスタ.店舗名称
        END + ' 御中' AS 納品先名
     
     --【12】納品先住所
     , '〒' + M_納品先情報_店舗マスタ.所在地郵便番号 + ' '
       + IsNull(M_納品先情報_店舗マスタ.所在地1, '')
       + IsNull(M_納品先情報_店舗マスタ.所在地2, '') AS 納品先住所
     
     --【13】納品先連絡先（発注書かつ納品先宛先名<>企業名の場合は帳合先名も含む）
     , 'TEL:' + M_納品先情報_店舗マスタ.電話番号 + ' FAX:' + M_納品先情報_店舗マスタ.FAX番号
        +
       CASE WHEN (WK_MAIN.送信内容区分 = 1) AND (IsNull(M_発注先情報_自社管理情報.宛先表示名称, '') <> M_納品先情報_企業マスタ.企業名称)
            --▼発注書かつ納品先宛先名<>企業名の場合▼ ⇒ 帳合先名を含む
            THEN NCHAR(13) + NCHAR(10) + '帳合先：' + M_納品先情報_企業マスタ.企業名称
            --▼上記以外の場合▼
            ELSE ''
        END AS 納品先連絡先
     
     --【14】説明文1
     , CASE WHEN WK_MAIN.送信内容区分 = 1
            --▼発注書の場合▼
            THEN CASE WHEN WK_MAIN.再送信フラグ = 0
                      --▽初回送信の場合▽ ⇒ 発注数のみ
                      THEN '発注数'
                      --▽再送信の場合▽ ⇒ 前回送信時発注数の説明あり
                      ELSE '(前回送信発注数 >> )発注数'
                  END 
            --▼受注確定書の場合▼
            ELSE CASE WHEN WK_MAIN.再送信フラグ = 0
                      --▽初回送信の場合▽ ⇒ 受注数の説明あり
                      THEN '受注数'
                      --▽再送信の場合▽ ⇒ 前回送信受注数の説明あり
                      ELSE '(前回送信受注数 >> )受注数'
                  END 
        END AS 説明文1
     
     --【15】説明文2
     , CASE WHEN WK_MAIN.再送信フラグ = 0
            --▼初回送信の場合▼ ⇒ 空文字
            THEN ''
            --▼再送信の場合▼ ⇒ 説明文表示
            ELSE CASE WHEN WK_MAIN.送信内容区分 = 1
                      --▽発注書の場合▽
                      THEN '※前回送信時と発注数の差異が無い場合は発注数のみ表示' + NCHAR(13) + NCHAR(10)
                      --▽受注確定書の場合▽
                      ELSE '※前回送信時と受注数の差異が無い場合は受注数のみ表示' + NCHAR(13) + NCHAR(10)
                  END 
        END AS 説明文2
     
     --【16】備考1
     --【17】備考2
     --【18】備考3
     -- ※備考がなければ行を詰める
     , CASE WHEN WK_MAIN.備考1= '' THEN '' ELSE WK_MAIN.備考1 + NCHAR(13) + NCHAR(10) END AS 備考1
     , CASE WHEN WK_MAIN.備考2= '' THEN '' ELSE WK_MAIN.備考2 + NCHAR(13) + NCHAR(10) END AS 備考1
     , CASE WHEN WK_MAIN.備考3= '' THEN '' ELSE WK_MAIN.備考3 + NCHAR(13) + NCHAR(10) END AS 備考1
     
     --【19】送信者名
     , M_送信元情報_仕入先マスタ.仕入先名称 + ' ' + M_送信元情報_営業所マスタ.営業所名称 AS COL_19
     
     --【20】送信者住所
     , '〒' + M_送信元情報_営業所マスタ.所在地郵便番号 + ' ' + IsNull(M_送信元情報_営業所マスタ.所在地1, '') + IsNull(M_送信元情報_営業所マスタ.所在地2, '') AS COL_20
     
     --【21】送信者連絡先
     --         ※電話番号 ⇒ 発注ユーザ名にコロン区切りで電話番号を含む場合はその番号を表示
     --         ※FAX番号 ⇒ 表示自社FAX番号が存在する場合はその番号を表示
     , 'TEL:'
        +
       CASE WHEN CHARINDEX(':', IsNull(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名, '')) <> 0
            --▼発注ユーザ名にコロン区切りで電話番号を含む場合▼ ⇒ その番号を表示
            THEN RIGHT(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名, LEN(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名)-CHARINDEX(':', M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名))
            --▼上記以外の場合▼ ⇒ 送信元営業所マスタの電話番号を表示
            ELSE IsNull(M_送信元情報_営業所マスタ.電話番号, '')
        END 
        +
       '　FAX:'
        +
       CASE WHEN IsNull(M_納品先情報_自社管理情報.表示自社FAX番号, '') <> ''
            --▼表示自社FAX番号が存在する場合▼ ⇒ その番号を表示
            THEN M_納品先情報_自社管理情報.表示自社FAX番号
            --▼上記以外の場合▼ ⇒ 送信元営業所マスタのFAX番号を表示
            ELSE IsNull(M_送信元情報_営業所マスタ.FAX番号, '')
        END AS 送信者連絡先
     
     --【21】送信者担当者名
     , CASE WHEN IsNull(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名, '') <> ''
            --▼発注ﾕｰｻﾞ情報が存在する場合▼
            THEN '　担当者:'
                  +
                 CASE WHEN CHARINDEX(':', M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名) <> 0
                      THEN LEFT(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名, CHARINDEX(':', M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名)-1)
                      ELSE M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名
                  END + NCHAR(13) + NCHAR(10)
            --▼発注ﾕｰｻﾞ情報が存在しない場合▼
            ELSE ''
        END AS COL_22

--▼▼▼▼▼ FROM 句 ▼▼▼▼▼
  FROM (SELECT WTN_受発注情報送信対象.送信先
             , WTN_受発注情報送信対象.送信内容区分
             , WTN_受発注情報送信対象.送信先区分
             , WTN_受発注情報送信対象.送信先企業区分
             , WTN_受発注情報送信対象.送信先企業CD
             , WTN_受発注情報送信対象.送信先店舗CD
             , WTN_受発注情報送信対象.送信元企業区分
             , WTN_受発注情報送信対象.送信元企業CD
             , WTN_受発注情報送信対象.送信元店舗CD
             , N_入出荷予定伝票HF.発注元仕入先CD
             , N_入出荷予定伝票HF.発注元営業所CD
             , CASE WHEN WTN_受発注情報送信対象.送信先区分 = 1 THEN N_入出荷予定伝票HF.発注先仕入先CD ELSE NULL END AS 発注先仕入先CD
             , CASE WHEN WTN_受発注情報送信対象.送信先区分 = 1 THEN N_入出荷予定伝票HF.発注先営業所CD ELSE NULL END AS 発注先営業所CD
             , N_入出荷予定伝票HF.発注日
             , N_入出荷予定伝票HF.納品日
             , N_入出荷予定伝票MF.発注元受信伝票番号
             , CASE WHEN WTN_受発注情報送信対象.送信先区分 = 3 THEN N_入出荷予定伝票MF.帳合先仕入先CD ELSE NULL END AS 帳合先仕入先CD
             , CASE WHEN WTN_受発注情報送信対象.送信先区分 = 3 THEN N_入出荷予定伝票MF.帳合先営業所CD ELSE NULL END AS 帳合先営業所CD
             , N_入出荷予定伝票MF.納品先企業CD
             , N_入出荷予定伝票MF.納品先店舗CD
             , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1 THEN N_入出荷予定伝票HF.発注書納品備考 ELSE '' END AS 発注書納品備考
             , CASE WTN_受発注情報送信対象.送信内容区分
                    WHEN 1 THEN N_入出荷予定伝票HF.発注書備考1
                    WHEN 2 THEN N_入出荷予定伝票HF.受注確定書備考1
                    ELSE ''
                END AS 備考1
             , CASE WTN_受発注情報送信対象.送信内容区分
                    WHEN 1 THEN N_入出荷予定伝票HF.発注書備考2
                    WHEN 2 THEN N_入出荷予定伝票HF.受注確定書備考2
                    ELSE ''
                END AS 備考2
             , CASE WTN_受発注情報送信対象.送信内容区分
                    WHEN 1 THEN N_入出荷予定伝票HF.発注書備考3
                    WHEN 2 THEN N_入出荷予定伝票HF.受注確定書備考3
                    ELSE ''
                END AS 備考3
             , CASE WHEN MIN(IsNull(N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD, 0)) = 0 THEN 0 ELSE 1 END AS 再送信フラグ --※全伝票が送信済みの場合のみ再送信と判断
             , MAX(N_入出荷予定伝票HF.発注元仕入先買掛伝票番号) AS 最大伝票番号
             , MIN(N_入出荷予定伝票HF.発注元仕入先買掛伝票番号) AS 最小伝票番号
             , MAX(IsNull(TMP_発注情報.発注ﾕｰｻﾞID, N_入出荷予定伝票HF.ﾕｰｻﾞID)) AS 発注ﾕｰｻﾞID
             , MAX(IsNull(TMP_発注情報.発注元仕入先CD, N_入出荷予定伝票HF.発注元仕入先CD)) AS 発注ﾕｰｻﾞ仕入先CD
             , MAX(IsNull(TMP_発注情報.発注元仕入先CD, N_入出荷予定伝票HF.発注元営業所CD)) AS 発注ﾕｰｻﾞ営業所CD
             , N_入出荷予定伝票HF.伝票区分

          FROM WTN_受発注情報送信対象
          LEFT JOIN
               N_入出荷予定伝票HF
            ON N_入出荷予定伝票HF.発注元仕入先CD           = WTN_受発注情報送信対象.発注元仕入先CD
           AND N_入出荷予定伝票HF.発注元仕入先買掛伝票番号 = WTN_受発注情報送信対象.発注元仕入先買掛伝票番号
           AND N_入出荷予定伝票HF.伝票作成時納品日         = WTN_受発注情報送信対象.伝票作成時納品日
          LEFT JOIN
               N_入出荷予定伝票MF
            ON N_入出荷予定伝票MF.発注元仕入先CD           = N_入出荷予定伝票HF.発注元仕入先CD
           AND N_入出荷予定伝票MF.発注元仕入先買掛伝票番号 = N_入出荷予定伝票HF.発注元仕入先買掛伝票番号
           AND N_入出荷予定伝票MF.伝票作成時納品日         = N_入出荷予定伝票HF.伝票作成時納品日

          --▽▽▽▽▽ 送信履歴 JOIN ▽▽▽▽▽
          LEFT JOIN
               N_入出荷予定伝票HF_受発注情報送信履歴
            ON N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD           = WTN_受発注情報送信対象.発注元仕入先CD
           AND N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先買掛伝票番号 = WTN_受発注情報送信対象.発注元仕入先買掛伝票番号
           AND N_入出荷予定伝票HF_受発注情報送信履歴.伝票作成時納品日         = WTN_受発注情報送信対象.伝票作成時納品日
           AND N_入出荷予定伝票HF_受発注情報送信履歴.送信先企業区分           = WTN_受発注情報送信対象.送信先企業区分
           AND N_入出荷予定伝票HF_受発注情報送信履歴.送信先企業CD             = WTN_受発注情報送信対象.送信先企業CD
           AND N_入出荷予定伝票HF_受発注情報送信履歴.送信先店舗CD             = WTN_受発注情報送信対象.送信先店舗CD
           AND N_入出荷予定伝票HF_受発注情報送信履歴.直近履歴フラグ           = 1
          LEFT JOIN
               N_入出荷予定伝票MF_受発注情報送信履歴
            ON N_入出荷予定伝票MF_受発注情報送信履歴.発注元仕入先CD           = N_入出荷予定伝票MF.発注元仕入先CD
           AND N_入出荷予定伝票MF_受発注情報送信履歴.発注元仕入先買掛伝票番号 = N_入出荷予定伝票MF.発注元仕入先買掛伝票番号
           AND N_入出荷予定伝票MF_受発注情報送信履歴.伝票作成時納品日         = N_入出荷予定伝票MF.伝票作成時納品日
           AND N_入出荷予定伝票MF_受発注情報送信履歴.行番号                   = N_入出荷予定伝票MF.行番号
           AND N_入出荷予定伝票MF_受発注情報送信履歴.送信先企業区分           = WTN_受発注情報送信対象.送信先企業区分
           AND N_入出荷予定伝票MF_受発注情報送信履歴.送信先企業CD             = WTN_受発注情報送信対象.送信先企業CD
           AND N_入出荷予定伝票MF_受発注情報送信履歴.送信先店舗CD             = WTN_受発注情報送信対象.送信先店舗CD

          --▽▽▽▽▽ 発注情報 JOIN ▽▽▽▽▽
          LEFT JOIN
               (SELECT N_発注F.発注元仕入先CD
                     , N_発注F.発注元営業所CD
                     , N_発注F_締履歴.買掛伝票番号
                     , N_発注F_締履歴.行番号
                     , N_発注F.納品日 AS 伝票作成時納品日
                     , MAX(N_発注F.ﾕｰｻﾞID) AS 発注ﾕｰｻﾞID
                  FROM N_発注F
                  LEFT JOIN
                       N_発注F_締履歴
                    ON N_発注F_締履歴.仕入先発注ID = N_発注F.仕入先発注ID
                 GROUP BY
                       N_発注F.発注元仕入先CD
                     , N_発注F.発注元営業所CD
                     , N_発注F_締履歴.買掛伝票番号
                     , N_発注F_締履歴.行番号
                     , N_発注F.納品日
               ) TMP_発注情報
            ON TMP_発注情報.発注元仕入先CD   = N_入出荷予定伝票MF.発注元仕入先CD
           AND TMP_発注情報.買掛伝票番号     = N_入出荷予定伝票MF.発注元仕入先買掛伝票番号
           AND TMP_発注情報.伝票作成時納品日 = N_入出荷予定伝票MF.伝票作成時納品日
           AND TMP_発注情報.行番号           = N_入出荷予定伝票MF.行番号

        --▼▼▼▼▼ WHERE句 ▼▼▼▼▼
         WHERE WTN_受発注情報送信対象.SESSIONID                = @varSessionID
           AND WTN_受発注情報送信対象.作成日時                 = @varCreateDate
           AND WTN_受発注情報送信対象.サーバー名               = @varServerName
           AND WTN_受発注情報送信対象.スレッドINDEX            = @numThreadIndex
           AND WTN_受発注情報送信対象.発注元仕入先CD           = @numHacchuMotoShiiresakiCode
           AND WTN_受発注情報送信対象.発注元仕入先買掛伝票番号 = CASE WHEN @varHacchuMotoShiiresakiKaikakeDenpyoNo = '' THEN WTN_受発注情報送信対象.発注元仕入先買掛伝票番号 ELSE @varHacchuMotoShiiresakiKaikakeDenpyoNo END
           AND WTN_受発注情報送信対象.伝票作成時納品日         = CASE WHEN @varNouhinbiWhenCreatingDenpyo          = '' THEN WTN_受発注情報送信対象.伝票作成時納品日         ELSE @varNouhinbiWhenCreatingDenpyo          END
           AND WTN_受発注情報送信対象.送信先企業区分           = @numSendToKigyoKubun
           AND WTN_受発注情報送信対象.送信先企業CD             = @numSendToKigyoCode
           AND WTN_受発注情報送信対象.送信先店舗CD             = @numSendToTenpoCode

         GROUP BY
               WTN_受発注情報送信対象.送信先
             , WTN_受発注情報送信対象.送信内容区分
             , WTN_受発注情報送信対象.送信先区分
             , WTN_受発注情報送信対象.送信先企業区分
             , WTN_受発注情報送信対象.送信先企業CD
             , WTN_受発注情報送信対象.送信先店舗CD
             , WTN_受発注情報送信対象.送信元企業区分
             , WTN_受発注情報送信対象.送信元企業CD
             , WTN_受発注情報送信対象.送信元店舗CD
             , N_入出荷予定伝票HF.発注元仕入先CD
             , N_入出荷予定伝票HF.発注元営業所CD
             , CASE WHEN WTN_受発注情報送信対象.送信先区分 = 1 THEN N_入出荷予定伝票HF.発注先仕入先CD ELSE NULL END
             , CASE WHEN WTN_受発注情報送信対象.送信先区分 = 1 THEN N_入出荷予定伝票HF.発注先営業所CD ELSE NULL END
             , N_入出荷予定伝票HF.発注日
             , N_入出荷予定伝票HF.納品日
             , N_入出荷予定伝票MF.発注元受信伝票番号
             , CASE WHEN WTN_受発注情報送信対象.送信先区分 = 3 THEN N_入出荷予定伝票MF.帳合先仕入先CD ELSE NULL END
             , CASE WHEN WTN_受発注情報送信対象.送信先区分 = 3 THEN N_入出荷予定伝票MF.帳合先営業所CD ELSE NULL END
             , N_入出荷予定伝票MF.納品先企業CD
             , N_入出荷予定伝票MF.納品先店舗CD
             , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1 THEN N_入出荷予定伝票HF.発注書納品備考 ELSE '' END
             , CASE WTN_受発注情報送信対象.送信内容区分
                    WHEN 1 THEN N_入出荷予定伝票HF.発注書備考1
                    WHEN 2 THEN N_入出荷予定伝票HF.受注確定書備考1
                    ELSE ''
                END
             , CASE WTN_受発注情報送信対象.送信内容区分
                    WHEN 1 THEN N_入出荷予定伝票HF.発注書備考2
                    WHEN 2 THEN N_入出荷予定伝票HF.受注確定書備考2
                    ELSE ''
                END
             , CASE WTN_受発注情報送信対象.送信内容区分
                    WHEN 1 THEN N_入出荷予定伝票HF.発注書備考3
                    WHEN 2 THEN N_入出荷予定伝票HF.受注確定書備考3
                    ELSE ''
                END
             , N_入出荷予定伝票HF.伝票区分
              
       ) WK_MAIN

  --▽▽▽▽▽ 発注先情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_自社管理情報_仕入先ﾕｰｻﾞ_取引営業所 M_発注先情報_自社管理情報
    ON M_発注先情報_自社管理情報.仕入先CD     = WK_MAIN.発注元仕入先CD
   AND M_発注先情報_自社管理情報.取引仕入先CD = WK_MAIN.発注先仕入先CD
   AND M_発注先情報_自社管理情報.取引営業所CD = WK_MAIN.発注先営業所CD
  LEFT JOIN
       M_仕入先 M_発注先情報_仕入先マスタ
    ON M_発注先情報_仕入先マスタ.仕入先CD = WK_MAIN.発注先仕入先CD
  LEFT JOIN
       M_仕入先営業所 M_発注先情報_営業所マスタ
    ON M_発注先情報_営業所マスタ.仕入先CD = WK_MAIN.発注先仕入先CD
   AND M_発注先情報_営業所マスタ.営業所CD = WK_MAIN.発注先営業所CD

  --▽▽▽▽▽ 中帳合情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_自社管理情報_仕入先ﾕｰｻﾞ_取引営業所 M_中帳合情報_自社管理情報
    ON M_中帳合情報_自社管理情報.仕入先CD     = WK_MAIN.発注元仕入先CD
   AND M_中帳合情報_自社管理情報.取引仕入先CD = WK_MAIN.帳合先仕入先CD
   AND M_中帳合情報_自社管理情報.取引営業所CD = WK_MAIN.帳合先営業所CD
  LEFT JOIN
       M_仕入先 M_中帳合情報_仕入先マスタ
    ON M_中帳合情報_仕入先マスタ.仕入先CD = WK_MAIN.帳合先仕入先CD
  LEFT JOIN
       M_仕入先営業所 M_中帳合情報_営業所マスタ
    ON M_中帳合情報_営業所マスタ.仕入先CD = WK_MAIN.帳合先仕入先CD
   AND M_中帳合情報_営業所マスタ.営業所CD = WK_MAIN.帳合先営業所CD

  --▽▽▽▽▽ 納品先情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_自社管理情報_仕入先ﾕｰｻﾞ_店舗 M_納品先情報_自社管理情報
    ON M_納品先情報_自社管理情報.仕入先CD = WK_MAIN.発注元仕入先CD
   AND M_納品先情報_自社管理情報.企業CD   = WK_MAIN.納品先企業CD
   AND M_納品先情報_自社管理情報.店舗CD   = WK_MAIN.納品先店舗CD
  LEFT JOIN
       M_企業 M_納品先情報_企業マスタ
    ON M_納品先情報_企業マスタ.企業CD = WK_MAIN.納品先企業CD
  LEFT JOIN
       M_店舗 M_納品先情報_店舗マスタ
    ON M_納品先情報_店舗マスタ.企業CD = WK_MAIN.納品先企業CD
   AND M_納品先情報_店舗マスタ.店舗CD = WK_MAIN.納品先店舗CD

  --▽▽▽▽▽ 送信元情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_仕入先 M_送信元情報_仕入先マスタ
    ON M_送信元情報_仕入先マスタ.仕入先CD = WK_MAIN.送信元企業CD
  LEFT JOIN
       M_仕入先営業所 M_送信元情報_営業所マスタ
    ON M_送信元情報_営業所マスタ.仕入先CD = WK_MAIN.送信元企業CD
   AND M_送信元情報_営業所マスタ.営業所CD = WK_MAIN.送信元店舗CD
  LEFT JOIN
       M_企業 M_送信元情報_企業マスタ
    ON M_送信元情報_企業マスタ.企業CD = WK_MAIN.送信元企業CD
  LEFT JOIN
       M_店舗 M_送信元情報_店舗マスタ
    ON M_送信元情報_店舗マスタ.企業CD = WK_MAIN.送信元企業CD
   AND M_送信元情報_店舗マスタ.店舗CD = WK_MAIN.送信元店舗CD

  --▽▽▽▽▽ 発注ﾕｰｻﾞ情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_ユーザ M_発注ﾕｰｻﾞ情報
    ON WK_MAIN.発注ﾕｰｻﾞID     = M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞID
   AND WK_MAIN.発注元仕入先CD = M_発注ﾕｰｻﾞ情報.企業CD
   AND WK_MAIN.発注元営業所CD = M_発注ﾕｰｻﾞ情報.店舗CD





END


GO



