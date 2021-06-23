if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PN_データ取得_FAX送信_伝票単位]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PN_データ取得_FAX送信_伝票単位]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PN_データ取得_FAX送信_伝票単位
     @varSessionID varchar(20)                   /* ｾｯｼｮﾝID */
    ,@varCreateDate varchar(19)                  /* 作成日時 */
    ,@varServerName varchar(20)                  /* サーバー名 */
    ,@numThreadIndex numeric(6,0)                /* スレッドINDEX */
    ,@numHacchuMotoShiiresakiCode numeric(8,0)   /* 発注元仕入先CD */
    ,@varFaxNo varchar(13)                       /* 送信先FAX番号 */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PN_データ取得_FAX送信_伝票単位
 * 機能概要     : FAX送信サーバーへのPUTファイル作成用データを取得するプロシージャ
 * 引数         : varSessionID                : セッションID
 *              : varCreateDate               : 作成日時
 *              : varServerName               : サーバー名
 *              : numThreadIndex              : スレッドINDEX
 *              : numHacchuMotoShiiresakiCode : 発注元仕入先CD
 *              : varFaxNo                    : 送信先FAX番号（空文字指定で抽出条件より除外）
 * 戻値         : 取得レコード
 * 備考         : 
 * 更新履歴     : Rev 13.7.18 一括送信対応にあわせて『PN_データ取得_FAX送信』から移植  by 鈴木
 *              : Rev 16.1.20 伝票区分=2(返品)のマイナス対応 by 末永
 *              : Rev 19.2.8   No.18_056 発注書レイアウト変更(s-821) by 鈴木
 *              : Rev 21.6.23  No.158 仕入先間発注の利用エリア拡大対応（s-889） 引数に発注元仕入先CDを追加 by 鈴木
 ************************************************************************/


SELECT
     --【01】 送信先FAX情報
       WTN_受発注情報送信対象.送信先 AS 送信先FAX情報

     --【02】 タイトル
     ,  CASE WHEN N_入出荷予定伝票HF.伝票区分 = 2 
            --▼返品伝票の場合▼
            THEN '【返品】'
            --▼上記以外の場合▼
            ELSE ''
        END
         + 
        CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽
                      THEN '発注書'
                      --▽再送信の場合▽
                      ELSE '発注書(再送)'
                  END 
            --▼受注確定書の場合▼
            ELSE CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽
                      THEN '受注確定書'
                      --▽再送信の場合▽
                      ELSE '受注確定書(再送)'
                  END 
        END AS タイトル

     --【03】 日付タイトル
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN '発注日'
            --▼受注確定書の場合▼
            ELSE '受注日'
        END AS 日付タイトル
     
     --【04】 日付
     , CASE WHEN N_入出荷予定伝票HF.発注日 = ''
            THEN ''
            ELSE SUBSTRING(N_入出荷予定伝票HF.発注日,1,4) + '年'
                 + SUBSTRING(N_入出荷予定伝票HF.発注日,6,2) + '月'
                 + SUBSTRING(N_入出荷予定伝票HF.発注日,9,2) + '日'
        END AS 日付
     
     --【05】 伝票No
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼ ⇒ 発注元の買掛伝票番号を表示
            THEN WTN_受発注情報送信対象.発注元仕入先買掛伝票番号
            --▼受注確定書の場合▼
            ELSE CASE WHEN IsNull(N_入出荷予定伝票MF.発注元受信伝票番号, '') <> ''
                      --▽発注元受信伝票番号が存在する場合▽ ⇒ 発注元受信伝票番号を表示
                      THEN N_入出荷予定伝票MF.発注元受信伝票番号
                      --▽発注元受信伝票番号が存在しない場合▽ ⇒ 発注元買掛伝票番号を表示
                      ELSE WTN_受発注情報送信対象.発注元仕入先買掛伝票番号
                  END 
        END AS 伝票No
     
     --【06】 宛名 ※50バイト以下（テレネット側の制限）
     , CONVERT(VARCHAR(50)
               , CASE WTN_受発注情報送信対象.送信先区分
                      --▼送信先が『発注先』の場合▼ ⇒ 発注先のマスタ情報を表示
                      WHEN 1 THEN CASE WHEN IsNull(M_発注先情報_自社管理情報_営業所.宛先表示名称, '') <> '' THEN M_発注先情報_自社管理情報_営業所.宛先表示名称 ELSE M_発注先情報_仕入先マスタ.仕入先名称 + ' ' + M_発注先情報_営業所マスタ.営業所名称 END
                      --▼送信先が『発注元』の場合▼ ⇒ 発注元のマスタ情報を表示
                      WHEN 2 THEN M_発注元情報_営業所マスタ.営業所名称
                      --▼送信先が『中帳合』の場合▼ ⇒ 中帳合のマスタ情報を表示
                      WHEN 3 THEN CASE WHEN IsNull(M_中帳合情報_自社管理情報.宛先表示名称, '') <> '' THEN M_中帳合情報_自社管理情報.宛先表示名称 ELSE M_中帳合情報_仕入先マスタ.仕入先名称 + ' ' + M_中帳合情報_営業所マスタ.営業所名称 END
                      --▼送信先が『納品先』の場合▼ ⇒ 納品先のマスタ情報を表示
                      WHEN 4 THEN CASE WHEN M_納品先情報_企業マスタ.FAX番号 = M_納品先情報_店舗マスタ.FAX番号
                                       --▽納品先企業と店舗マスタのFAX番号が同じ場合▽ ⇒ 納品先企業の名称を表示
                                       THEN M_納品先情報_企業マスタ.企業名称
                                       --▽納品先企業と店舗マスタのFAX番号が違う場合▽ ⇒ 納品先店舗の名称を表示
                                       ELSE CASE WHEN IsNull(M_納品先情報_自社管理情報_店舗.宛先表示名称, '') <> '' THEN M_納品先情報_自社管理情報_店舗.宛先表示名称 ELSE M_納品先情報_企業マスタ.企業名称     + ' ' + M_納品先情報_店舗マスタ.店舗名称 END
                                   END 
                  END
              ) AS 宛名
     
     --【07】 納品先情報1（宛名）
     , CASE WHEN IsNull(M_納品先情報_自社管理情報_店舗.宛先表示名称, '') <> '' THEN M_納品先情報_自社管理情報_店舗.宛先表示名称 ELSE M_納品先情報_企業マスタ.企業名称     + ' ' + M_納品先情報_店舗マスタ.店舗名称 END + ' 御中' AS 納品先情報1
     
     --【08】 納品先情報2（住所1）
     , '〒' + M_納品先情報_店舗マスタ.所在地郵便番号 + ' ' + M_納品先情報_店舗マスタ.所在地1  AS 納品先情報2
     
     --【09】 納品先情報3（住所2）
     , M_納品先情報_店舗マスタ.所在地2 AS 納品先情報3
     
     --【10】 納品先情報4（電話番号）
     , CASE WHEN IsNull(M_納品先情報_店舗マスタ.電話番号, '') = ''
	        THEN ''
			ELSE 'TEL:' + M_納品先情報_店舗マスタ.電話番号
	    END AS 納品先情報4
     
	 --【11】 納品先情報5（FAX番号）
     , CASE WHEN IsNull(M_納品先情報_店舗マスタ.FAX番号, '')  = ''
	        THEN ''
			ELSE 'FAX:' + M_納品先情報_店舗マスタ.FAX番号
	    END AS 納品先情報5
     
     --【12】 納品先情報6（帳合先名）
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN CASE WHEN IsNull(M_発注先情報_自社管理情報_営業所.宛先表示名称, '') <> M_納品先情報_企業マスタ.企業名称
                      --▽納品先宛先名<>企業名▽ ⇒ 帳合先名として企業名を表示
                      THEN '帳合先：' + M_納品先情報_企業マスタ.企業名称
                      --▽上記以外の場合▽ ⇒ 表示無し
                      ELSE ''
                  END 
            --▼受注確定書の場合▼ ⇒ 表示無し
            ELSE ''
        END AS 納品先情報6
     
     --【13】 自社情報1（名称）
     , M_送信元情報_仕入先マスタ.仕入先名称 + ' ' + M_送信元情報_営業所マスタ.営業所名称 AS 自社情報1
     
     --【14】 自社情報2（電話番号、FAX番号）
     --  ※電話番号 ⇒ 発注ユーザ名にコロン区切りで電話番号を含む場合はその番号を表示
     ,   'TEL:' + CASE WHEN CHARINDEX(':', IsNull(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名, '')) <> 0
                       THEN RIGHT(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名, LEN(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名)-CHARINDEX(':', M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名))
                       ELSE IsNull(M_送信元情報_営業所マスタ.電話番号, '')
                   END AS 自社情報2
     
     --【15】 自社情報3（担当者）
     --  ※ユーザ名に電話番号を含む場合は除去
     , CASE WHEN IsNull(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名, '') <> ''
            THEN '発注担当者　　　'
			     + CASE WHEN CHARINDEX(':', M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名) <> 0
                        THEN LEFT(M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名, CHARINDEX(':', M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名)-1)
                        ELSE M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞ名
                    END 
            ELSE ''
        END AS 自社情報3
     
     --【16】 納品日
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN SUBSTRING(N_入出荷予定伝票HF.納品日,1,4) + '年' + SUBSTRING(N_入出荷予定伝票HF.納品日,6,2) + '月' + SUBSTRING(N_入出荷予定伝票HF.納品日,9,2) + '日'
            --▼受注確定書の場合▼
            ELSE '' 
        END AS 納品日
     
     --【17】 納品日補助情報
     , CASE WHEN IsNull(N_入出荷予定伝票HF_受発注情報送信履歴.送信時納品日, N_入出荷予定伝票HF.納品日) = N_入出荷予定伝票HF.納品日
            --▽初回送信または前回送信時と納品日に差異無し▽ ⇒ 納品備考
            THEN IsNull(N_入出荷予定伝票HF.発注書納品備考, '')
            --▽上記以外（再送信かつ納品日差異あり）▽ ⇒ 納品備考 + 前回送信時納品日
            ELSE IsNull(N_入出荷予定伝票HF.発注書納品備考, '')
                 + '(前回送信納品日:'
                 + SUBSTRING(N_入出荷予定伝票HF_受発注情報送信履歴.送信時納品日,1,4) + '年'
                 + SUBSTRING(N_入出荷予定伝票HF_受発注情報送信履歴.送信時納品日,6,2) + '月'
                 + SUBSTRING(N_入出荷予定伝票HF_受発注情報送信履歴.送信時納品日,9,2) + '日)'
        END AS 納品日補助情報
     
     --【18】 ヘッダ項目名1
     , CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
            --▼初回送信の場合▼ ⇒ 表示しない
            THEN ''
            --▼再送信の場合▼ ⇒ "前回送信"
            ELSE '前回送信' 
        END AS ヘッダ項目名1
     
     --【19】 ヘッダ項目名2
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽ ⇒ 表示しない
                      THEN ''
                      --▽再送信の場合▽ ⇒ "発注数"
                      ELSE '発注数'
                  END 
            --▼受注確定書の場合▼
            ELSE CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽ ⇒ "受信発注数"
                      THEN '受信発注数'
                      --▽再送信の場合▽ ⇒ "発注数"
                      ELSE '発注数'
                  END
        END AS ヘッダ項目名2
     
	 --【20】 仕入先名
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN ''
            --▼受注確定書の場合▼
            ELSE M_発注先情報_仕入先マスタ.仕入先名称
        END AS 仕入先名
	 
     --【21】 行番号
     , N_入出荷予定伝票MF.行番号 AS 行番号
     
     --【22】 商品名称
     , CASE WHEN IsNull(N_入出荷予定伝票MF.発注元仕入先食材CD, '') = '' THEN N_入出荷予定伝票MF_コード無し.食材名称 ELSE M_食材情報_発注元.食材名 END AS 商品名称
     
     --【23】 規格
     , CASE WHEN IsNull(N_入出荷予定伝票MF.発注元仕入先食材CD, '') = '' THEN N_入出荷予定伝票MF_コード無し.規格     ELSE M_食材情報_発注元.規格   END AS 規格
     
     --【24】 入数
     , CASE WHEN IsNull(N_入出荷予定伝票MF.発注元仕入先食材CD, '') = '' THEN N_入出荷予定伝票MF_コード無し.入数     ELSE M_食材情報_発注元.入数   END AS 入数
     
     --【25】 前回数
     , CASE WHEN N_入出荷予定伝票HF.伝票区分 = 1 THEN 1 ELSE -1 END
        *
       CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽ ⇒ NULL
                      THEN NULL
                      --▽再送信の場合▽ ⇒ 前回送信時数量と発注数が異なれば前回送信時数量を表示
                      ELSE CASE WHEN IsNull(N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量
                                ELSE NULL
                            END 
					   
                  END 
            --▼受注確定書の場合▼
            ELSE CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽ ⇒ 発注時数量
                      THEN CASE WHEN IsNull(TMP_発注情報.入力発注数, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN TMP_発注情報.入力発注数
                                ELSE NULL
                            END
                      --▽再送信の場合▽ ⇒ 前回送信時数量と発注数が異なれば前回送信時数量を表示
                      ELSE CASE WHEN IsNull(N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量
                                ELSE NULL
                            END
                  END
        END AS 前回数
     
     --【26】 前回単位
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽ ⇒ 空文字
                      THEN ''
                      --▽再送信の場合▽ ⇒ 前回送信時数量が存在し、数量が異なれば表示
                      ELSE CASE WHEN N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量 Is Not Null
					                 AND IsNull(N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN CASE N_入出荷予定伝票MF.単位区分 WHEN 1 THEN 'ケース' WHEN 2 THEN 'バラ' END
                                ELSE ''
                            END 
                  END 
            --▼受注確定書の場合▼
            ELSE CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽ ⇒ 発注時数量が存在すれば表示
                      THEN CASE WHEN TMP_発注情報.入力発注数 Is Not Null
					                 AND IsNull(TMP_発注情報.入力発注数, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN CASE N_入出荷予定伝票MF.単位区分 WHEN 1 THEN 'ケース' WHEN 2 THEN 'バラ' END
                                ELSE ''
                            END 
                      --▽再送信の場合▽ ⇒ 前回送信時数量が存在し、数量が異なれば表示
                      ELSE CASE WHEN N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量 Is Not Null
					                 AND IsNull(N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN CASE N_入出荷予定伝票MF.単位区分 WHEN 1 THEN 'ケース' WHEN 2 THEN 'バラ' END
                                ELSE ''
                            END 
                  END
        END AS 前回単位
     
     --【27】 矢印
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽ ⇒ 空文字
                      THEN ''
                      --▽再送信の場合▽ ⇒ 前回送信時数量と発注数が異なれば表示
                      ELSE CASE WHEN IsNull(N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN '⇒'
                                ELSE ''
                            END 
                  END 
            --▼受注確定書の場合▼
            ELSE CASE WHEN N_入出荷予定伝票HF_受発注情報送信履歴.発注元仕入先CD Is Null
                      --▽初回送信の場合▽ ⇒ 発注時数量と発注数が異なれば表示
                      THEN CASE WHEN IsNull(TMP_発注情報.入力発注数, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN '⇒'
                                ELSE ''
                            END 
                      --▽再送信の場合▽ ⇒ 前回送信時数量と発注数が異なれば表示
                      ELSE CASE WHEN IsNull(N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量, N_入出荷予定伝票MF.数量) <> N_入出荷予定伝票MF.数量
                                THEN '⇒'
                                ELSE ''
                            END 
                  END
        END AS 矢印
     
     --【28】 発注数（ケース）
     , CASE N_入出荷予定伝票MF.単位区分 WHEN 1 THEN CASE N_入出荷予定伝票HF.伝票区分 WHEN 2 THEN -1 ELSE 1 END * N_入出荷予定伝票MF.数量 WHEN 2 THEN NULL END AS 発注数_ケース
     
     --【29】 発注数（バラ）
     , CASE N_入出荷予定伝票MF.単位区分 WHEN 2 THEN CASE N_入出荷予定伝票HF.伝票区分 WHEN 2 THEN -1 ELSE 1 END * N_入出荷予定伝票MF.数量 WHEN 1 THEN NULL END AS 発注数_バラ
     
     --【30】 注釈
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1 THEN '発注' ELSE '受注' END
       + '情報最終更新日時 '
       + SUBSTRING(N_入出荷予定伝票HF.更新日付, 1,4) + '年'
       + SUBSTRING(N_入出荷予定伝票HF.更新日付, 6,2) + '月'
       + SUBSTRING(N_入出荷予定伝票HF.更新日付, 9,2) + '日 '
       + SUBSTRING(N_入出荷予定伝票HF.更新日付,12,2) + ':'
       + SUBSTRING(N_入出荷予定伝票HF.更新日付,15,2) AS 注釈
     
     --【31】 備考1
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1 THEN N_入出荷予定伝票HF.発注書備考1 ELSE N_入出荷予定伝票HF.受注確定書備考1 END AS 備考1
     
     --【32】 備考2
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1 THEN N_入出荷予定伝票HF.発注書備考2 ELSE N_入出荷予定伝票HF.受注確定書備考2 END AS 備考2
     
     --【33】 備考3
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1 THEN N_入出荷予定伝票HF.発注書備考3 ELSE N_入出荷予定伝票HF.受注確定書備考3 END AS 備考3
     
	 --【34】 自社情報
	 , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN '要返信　⇒　'
			     + CASE WHEN IsNull(M_納品先情報_自社管理情報_店舗.表示自社FAX番号, '') <> ''
                        THEN M_納品先情報_自社管理情報_店舗.表示自社FAX番号
                        ELSE IsNull(M_送信元情報_営業所マスタ.FAX番号, '')
                    END
            --▼受注確定書の場合▼
            ELSE '' 
        END AS 自社情報
     
     --【35】 宛名コード
	 , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN '発注先ＣＤ　' + IsNull(M_発注先情報_自社管理情報_仕入先.取引仕入先自社管理CD, '')
            --▼受注確定書の場合▼
            ELSE '' 
        END AS 宛名コード
	 
     --【36】 宛名情報1
	 , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN 'ＴＥＬ：' + IsNull(M_発注先情報_営業所マスタ.電話番号, '')
            --▼受注確定書の場合▼
            ELSE '' 
        END AS 宛名情報1
	 
     --【37】 宛名情報2
	 , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN 'ＦＡＸ：' + IsNull(M_発注先情報_営業所マスタ.FAX番号, '')
            --▼受注確定書の場合▼
            ELSE '' 
        END AS 宛名情報2
	 
     --【38】 納品希望日
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN '納品希望日'
            --▼受注確定書の場合▼
            ELSE '' 
        END AS 納品希望日
	 
     --【39】 確定日
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN ''
            --▼受注確定書の場合▼
            ELSE SUBSTRING(N_入出荷予定伝票HF.納品日,1,4) + '年' + SUBSTRING(N_入出荷予定伝票HF.納品日,6,2) + '月' + SUBSTRING(N_入出荷予定伝票HF.納品日,9,2) + '日'
        END AS 確定日
     
     --【40】 ロット
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN 'ロット'
            --▼受注確定書の場合▼
            ELSE '' 
        END AS ロット
	 
     --【41】 運賃
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN '運賃'
            --▼受注確定書の場合▼
            ELSE '' 
        END AS 運賃
	 
     --【42】 円(税抜)
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN '円(税抜)'
            --▼受注確定書の場合▼
            ELSE '' 
        END AS [円(税抜)]
	 
     --【43】 納品先情報
	 , IsNull(M_納品先情報_自社管理情報_企業.企業自社管理CD, '') + '（得意先コード）' AS 納品先情報

     --【44】 国分商品CD
	 , IsNull(N_入出荷予定伝票MF.発注元仕入先食材CD, '') AS 国分商品CD

     --【45】 得意先商品CD
     , IsNull(M_仕入先発注_オーダーブック.企業食材CD, '') AS 得意先商品CD

     --【46】 名前
     , CASE WHEN WTN_受発注情報送信対象.送信内容区分 = 1
            --▼発注書の場合▼
            THEN '発注書：' + WTN_受発注情報送信対象.発注元仕入先買掛伝票番号
            --▼受注確定書の場合▼
            ELSE '受注確定書：' + WTN_受発注情報送信対象.発注元仕入先買掛伝票番号
        END AS 名前
     
--▼▼▼▼▼ FROM 句 ▼▼▼▼▼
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
  LEFT JOIN
       M_業者食材 M_食材情報_発注元
    ON M_食材情報_発注元.仕入先CD     = N_入出荷予定伝票MF.発注元仕入先CD
   AND M_食材情報_発注元.仕入先食材CD = N_入出荷予定伝票MF.発注元仕入先食材CD
  LEFT JOIN
       M_仕入先発注_オーダーブック
    ON M_仕入先発注_オーダーブック.仕入先CD     = N_入出荷予定伝票MF.発注元仕入先CD
   AND M_仕入先発注_オーダーブック.企業CD       = N_入出荷予定伝票MF.納品先企業CD
   AND M_仕入先発注_オーダーブック.仕入先食材CD = N_入出荷予定伝票MF.発注元仕入先食材CD
  LEFT JOIN
       N_入出荷予定伝票MF_コード無し
    ON N_入出荷予定伝票MF_コード無し.発注元仕入先CD           = N_入出荷予定伝票MF.発注元仕入先CD
   AND N_入出荷予定伝票MF_コード無し.発注元仕入先買掛伝票番号 = N_入出荷予定伝票MF.発注元仕入先買掛伝票番号
   AND N_入出荷予定伝票MF_コード無し.伝票作成時納品日         = N_入出荷予定伝票MF.伝票作成時納品日
   AND N_入出荷予定伝票MF_コード無し.行番号                   = N_入出荷予定伝票MF.行番号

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
  
  --▽▽▽▽▽ 発注先情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_自社管理情報_仕入先ﾕｰｻﾞ_取引仕入先 M_発注先情報_自社管理情報_仕入先
    ON M_発注先情報_自社管理情報_仕入先.仕入先CD     = N_入出荷予定伝票HF.発注元仕入先CD
   AND M_発注先情報_自社管理情報_仕入先.取引仕入先CD = N_入出荷予定伝票HF.発注先仕入先CD
  LEFT JOIN
       M_自社管理情報_仕入先ﾕｰｻﾞ_取引営業所 M_発注先情報_自社管理情報_営業所
    ON M_発注先情報_自社管理情報_営業所.仕入先CD     = N_入出荷予定伝票HF.発注元仕入先CD
   AND M_発注先情報_自社管理情報_営業所.取引仕入先CD = N_入出荷予定伝票HF.発注先仕入先CD
   AND M_発注先情報_自社管理情報_営業所.取引営業所CD = N_入出荷予定伝票HF.発注先営業所CD
  LEFT JOIN
       M_仕入先 M_発注先情報_仕入先マスタ
    ON M_発注先情報_仕入先マスタ.仕入先CD = N_入出荷予定伝票HF.発注先仕入先CD
  LEFT JOIN
       M_仕入先営業所 M_発注先情報_営業所マスタ
    ON M_発注先情報_営業所マスタ.仕入先CD = N_入出荷予定伝票HF.発注先仕入先CD
   AND M_発注先情報_営業所マスタ.営業所CD = N_入出荷予定伝票HF.発注先営業所CD
  
  --▽▽▽▽▽ 発注元情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_仕入先営業所 M_発注元情報_営業所マスタ
    ON M_発注元情報_営業所マスタ.仕入先CD = N_入出荷予定伝票HF.発注元仕入先CD
   AND M_発注元情報_営業所マスタ.営業所CD = N_入出荷予定伝票HF.発注元営業所CD
  
  --▽▽▽▽▽ 中帳合情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_自社管理情報_仕入先ﾕｰｻﾞ_取引営業所 M_中帳合情報_自社管理情報
    ON M_中帳合情報_自社管理情報.仕入先CD     = N_入出荷予定伝票HF.発注元仕入先CD
   AND M_中帳合情報_自社管理情報.取引仕入先CD = N_入出荷予定伝票MF.帳合先仕入先CD
   AND M_中帳合情報_自社管理情報.取引営業所CD = N_入出荷予定伝票MF.帳合先営業所CD
  LEFT JOIN
       M_仕入先 M_中帳合情報_仕入先マスタ
    ON M_中帳合情報_仕入先マスタ.仕入先CD = N_入出荷予定伝票MF.帳合先仕入先CD
  LEFT JOIN
       M_仕入先営業所 M_中帳合情報_営業所マスタ
    ON M_中帳合情報_営業所マスタ.仕入先CD = N_入出荷予定伝票MF.帳合先仕入先CD
   AND M_中帳合情報_営業所マスタ.営業所CD = N_入出荷予定伝票MF.帳合先営業所CD
  
  --▽▽▽▽▽ 納品先情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_自社管理情報_仕入先ﾕｰｻﾞ_企業 M_納品先情報_自社管理情報_企業
    ON M_納品先情報_自社管理情報_企業.仕入先CD = N_入出荷予定伝票HF.発注元仕入先CD
   AND M_納品先情報_自社管理情報_企業.企業CD   = N_入出荷予定伝票MF.納品先企業CD
  LEFT JOIN
       M_自社管理情報_仕入先ﾕｰｻﾞ_店舗 M_納品先情報_自社管理情報_店舗
    ON M_納品先情報_自社管理情報_店舗.仕入先CD = N_入出荷予定伝票HF.発注元仕入先CD
   AND M_納品先情報_自社管理情報_店舗.企業CD   = N_入出荷予定伝票MF.納品先企業CD
   AND M_納品先情報_自社管理情報_店舗.店舗CD   = N_入出荷予定伝票MF.納品先店舗CD
  LEFT JOIN
       M_企業 M_納品先情報_企業マスタ
    ON M_納品先情報_企業マスタ.企業CD = N_入出荷予定伝票MF.納品先企業CD
  LEFT JOIN
       M_店舗 M_納品先情報_店舗マスタ
    ON M_納品先情報_店舗マスタ.企業CD = N_入出荷予定伝票MF.納品先企業CD
   AND M_納品先情報_店舗マスタ.店舗CD = N_入出荷予定伝票MF.納品先店舗CD
  
  --▽▽▽▽▽ 送信元情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       M_仕入先 M_送信元情報_仕入先マスタ
    ON M_送信元情報_仕入先マスタ.仕入先CD = WTN_受発注情報送信対象.送信元企業CD
  LEFT JOIN
       M_仕入先営業所 M_送信元情報_営業所マスタ
    ON M_送信元情報_営業所マスタ.仕入先CD = WTN_受発注情報送信対象.送信元企業CD
   AND M_送信元情報_営業所マスタ.営業所CD = WTN_受発注情報送信対象.送信元店舗CD
  LEFT JOIN
       M_企業 M_送信元情報_企業マスタ
    ON M_送信元情報_企業マスタ.企業CD = WTN_受発注情報送信対象.送信元企業CD
  LEFT JOIN
       M_店舗 M_送信元情報_店舗マスタ
    ON M_送信元情報_店舗マスタ.企業CD = WTN_受発注情報送信対象.送信元企業CD
   AND M_送信元情報_店舗マスタ.店舗CD = WTN_受発注情報送信対象.送信元店舗CD

  --▽▽▽▽▽ 発注情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       (SELECT N_発注F.発注元仕入先CD
             , N_発注F.発注元営業所CD
             , N_発注F_締履歴.買掛伝票番号
             , N_発注F_締履歴.行番号
             , N_発注F.納品日 AS 伝票作成時納品日
             , SUM(N_発注F.発注数量) AS 入力発注数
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
  LEFT JOIN
       M_ユーザ M_発注ﾕｰｻﾞ情報
    ON M_発注ﾕｰｻﾞ情報.ﾕｰｻﾞID = IsNull(TMP_発注情報.発注ﾕｰｻﾞID, N_入出荷予定伝票HF.ﾕｰｻﾞID)
   AND M_発注ﾕｰｻﾞ情報.企業CD = IsNull(TMP_発注情報.発注元仕入先CD, N_入出荷予定伝票HF.発注元仕入先CD)
   AND M_発注ﾕｰｻﾞ情報.店舗CD = IsNull(TMP_発注情報.発注元営業所CD, N_入出荷予定伝票HF.発注元営業所CD)

  --▽▽▽▽▽ 一括送信用情報 JOIN ▽▽▽▽▽
  LEFT JOIN
       (SELECT SESSIONID
             , 作成日時
             , サーバー名
             , スレッドINDEX
             , 発注元仕入先CD
             , 送信先企業区分
             , 送信先企業CD
             , 送信先店舗CD
             , MIN(発注元仕入先買掛伝票番号) AS 最小伝票番号
             , COUNT(*) AS 伝票件数
          FROM WTN_受発注情報送信対象
         WHERE SESSIONID      = @varSessionID
           AND 作成日時       = @varCreateDate
           AND サーバー名     = @varServerName
           AND スレッドINDEX  = @numThreadIndex
           AND 発注元仕入先CD = @numHacchuMotoShiiresakiCode
           AND 送信方法区分   = 1
           AND 送信先         = CASE WHEN @varFaxNo <> '' THEN @varFaxNo ELSE WTN_受発注情報送信対象.送信先 END
         GROUP BY
               SESSIONID
             , 作成日時
             , サーバー名
             , スレッドINDEX
             , 発注元仕入先CD
             , 送信先企業区分
             , 送信先企業CD
             , 送信先店舗CD
       ) TMP_一括送信情報
    ON WTN_受発注情報送信対象.SESSIONID      = TMP_一括送信情報.SESSIONID
   AND WTN_受発注情報送信対象.作成日時       = TMP_一括送信情報.作成日時
   AND WTN_受発注情報送信対象.サーバー名     = TMP_一括送信情報.サーバー名
   AND WTN_受発注情報送信対象.スレッドINDEX  = TMP_一括送信情報.スレッドINDEX
   AND WTN_受発注情報送信対象.発注元仕入先CD = TMP_一括送信情報.発注元仕入先CD
   AND WTN_受発注情報送信対象.送信先企業区分 = TMP_一括送信情報.送信先企業区分
   AND WTN_受発注情報送信対象.送信先企業CD   = TMP_一括送信情報.送信先企業CD
   AND WTN_受発注情報送信対象.送信先店舗CD   = TMP_一括送信情報.送信先店舗CD

--▼▼▼▼▼ WHERE句 ▼▼▼▼▼
 WHERE WTN_受発注情報送信対象.SESSIONID      = @varSessionID
   AND WTN_受発注情報送信対象.作成日時       = @varCreateDate
   AND WTN_受発注情報送信対象.サーバー名     = @varServerName
   AND WTN_受発注情報送信対象.スレッドINDEX  = @numThreadIndex
   AND WTN_受発注情報送信対象.発注元仕入先CD = @numHacchuMotoShiiresakiCode
   AND WTN_受発注情報送信対象.送信方法区分   = 1
   AND WTN_受発注情報送信対象.送信先         = CASE WHEN @varFaxNo <> '' THEN @varFaxNo ELSE WTN_受発注情報送信対象.送信先 END

--▼▼▼▼▼ ORDER BY 句 ▼▼▼▼▼
ORDER BY
      N_入出荷予定伝票HF.発注元仕入先CD
    , N_入出荷予定伝票HF.発注元仕入先買掛伝票番号
    , N_入出荷予定伝票MF.行番号


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
