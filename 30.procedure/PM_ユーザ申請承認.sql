if exists (select * from sysobjects where id = object_id('PM_ﾕｰｻﾞ申請承認') and sysstat & 0xf = 4)
        drop procedure PM_ﾕｰｻﾞ申請承認
GO

CREATE PROCEDURE PM_ﾕｰｻﾞ申請承認
         @numShinseiId  numeric(32,0)   /* 申請ID */
        ,@varUserId     varchar(8)      /* ﾕｰｻﾞID */

AS
BEGIN

/************************************************************************
 *  オブジェクト: ストアドプロシージャ
 *  関数名      : dbo.PM_ユーザ申請承認
 *  機能概要    : M_登録申請**テーブルのデータをマスタに登録する
 *  引数        : numShinseiId : 申請ID
 *              : varUserId    : ﾕｰｻﾞID
 *  戻値        : エラーコード（正常時は0・不正時は99）
 *              :   正常時                                  0
 *              :   一時テーブル登録エラー時                10
 *              :   ASPITコード登録エラー時                 20
 *              :   マスタテーブルコピーエラー時            30
 *              :   M_登録申請管理ステータス更新エラー時    40
 *  備考        : 
 *  更新履歴    : Rev 14.2.3 新規作成 by 江崎
 ************************************************************************/
        DECLARE @varQuery           nvarchar(4000)          -- SQL文
        DECLARE @vcrColumnNm        varchar(40)             -- テーブルカラム名称
        DECLARE @intError           int                     -- エラーコード

        DECLARE @varTableNm_S       varchar(50)             -- テーブル名称(登録申請)
        DECLARE @varTableNm_M       varchar(50)             -- テーブル名称(マスタ)
        DECLARE @varUpdCd_1         varchar(50)             -- 項目名称1
        DECLARE @varUpdCd_2         varchar(50)             -- 項目名称2
        DECLARE @intUserFlg         int                     -- ユーザID追加フラグ
        DECLARE @intUpdateDateFlg   int                     -- 更新日付追加フラグ

        DECLARE @varMakeQuery       nvarchar(4000)          -- 作成SQL文

        DECLARE @varSysDate         varchar(19)             -- システム日付

        DECLARE @numShinseiKbn      numeric(3, 0)           --[M_登録申請管理].[申請区分]

        DECLARE @varUpdSiresaki     varchar(50)             --発注先仕入先/発注元仕入先判定用

        DECLARE @numGyotaiCd        numeric(4, 0)           --[M_登録申請_店舗マスタ].[業態CD]
        DECLARE @numTikuCd          numeric(4, 0)           --[M_登録申請_店舗マスタ].[地区CD]
        DECLARE @intUpdGyotaiCd     int                     --更新業態CD
        DECLARE @intUpdTikuCd       int                     --更新地区CD


        /* 更新ASPITコード */
        DECLARE @varAspitCd_1     varchar(50)
        DECLARE @varAspitCd_2     varchar(50)

        /* 一時テーブル作成 */
        CREATE TABLE #ユーザ申請情報(
             登録元テーブル      varchar(100)
            ,登録先テーブル      varchar(100)
            ,更新ASPITCD_1       varchar(100)
            ,更新ASPITCD_2       varchar(100)
            ,ユーザID追加フラグ  int
            ,更新日付追加フラグ  int
        )


        /*-------------------------------------*/
        /*   登録申請管理より申請区分を取得    */
        /*-------------------------------------*/
        SELECT
            @numShinseiKbn = 申請区分
        FROM
            M_登録申請管理
        WHERE
            申請ID = @numShinseiId
 
        /* エラー時はエラー処理へ */
        IF @@error <> 0 GOTO Error_Exit
        
        SET @varAspitCd_1 = ''
        SET @varAspitCd_2 = ''

        /************************************************/
        /*    申請区分により、登録マスタを判定          */
        /************************************************/

        SET @intError = 10

        /* 仕入先 */
        IF @numShinseiKbn = 203
            BEGIN
                /*-------------------------------------*/
                /*    ASPIT仕入先CDを取得              */
                /*-------------------------------------*/
                SELECT
                    @varAspitCd_1 = ASPIT仕入先CD
                FROM
                    M_登録申請管理_仕入先ﾕｰｻﾞ_取引仕入先
                WHERE
                    申請ID = @numShinseiId

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit


                /*----------------------------------------------*/
                /*    発注先仕入先CD/発注元仕入先CDの判定       */
                /*----------------------------------------------*/
                SELECT
                    @varUpdSiresaki = 
                    CASE WHEN 発注先仕入先CD IS NULL THEN '発注先仕入先CD'
                    ELSE '発注元仕入先CD' END
                FROM
                    M_登録申請_仕入先発注_仕入先関連
                WHERE
                    申請ID = @numShinseiId

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit

                /*-------------------------------------------------------*/
                /*    申請テーブル・登録マスタを一時テーブルに登録       */
                /*-------------------------------------------------------*/
                INSERT INTO #ユーザ申請情報 
                SELECT
                       'M_登録申請_仕入先マスタ'
                      ,'M_仕入先'
                      ,'仕入先CD'
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_仕入先発注_仕入先間取引設定'
                      ,'M_仕入先発注_仕入先間取引設定'
                      ,@varUpdSiresaki
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_仕入先発注_連携DL対象発注先仕入先'
                      ,'M_仕入先発注_連携DL対象発注先仕入先'
                      ,'発注先仕入先CD'
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_仕入先発注_仕入先関連'
                      ,'M_仕入先発注_仕入先関連'
                      ,@varUpdSiresaki
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_自社管理情報_仕入先ﾕｰｻﾞ_取引仕入先'
                      ,'M_自社管理情報_仕入先ﾕｰｻﾞ_取引仕入先'
                      ,'取引仕入先CD'
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_緊急連絡先_取引先'
                      ,'M_緊急連絡先_取引先'
                      ,'企業CD'
                      ,''
                      ,0
                      ,0
                UNION
                SELECT
                       'M_登録申請_請求'
                      ,'D_請求'
                      ,'企業CD'
                      ,''
                      ,0
                      ,1

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit

           END


        /* 企業 */
        IF @numShinseiKbn = 201
            BEGIN
                /*-------------------------------------*/
                /*    ASPIT企業CDを取得                */
                /*-------------------------------------*/
                SELECT
                    @varAspitCd_1 = ASPIT企業CD
                FROM
                    M_登録申請管理_仕入先ﾕｰｻﾞ_企業
                WHERE
                    申請ID = @numShinseiId

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit


                /*-------------------------------------------------------*/
                /*    申請テーブル・登録マスタを一時テーブルに登録       */
                /*-------------------------------------------------------*/
                INSERT INTO #ユーザ申請情報  
                SELECT
                       'M_登録申請_企業マスタ'
                      ,'M_企業'
                      ,'企業CD'
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_企業修正マスタ'
                      ,'M_企業修正'
                      ,'企業CD'
                      ,''
                      ,0
                      ,0
                UNION
                SELECT
                       'M_登録申請_企業仕入先マスタ'
                      ,'M_企業仕入先'
                      ,'企業CD'
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_自社管理情報_仕入先ﾕｰｻﾞ_企業'
                      ,'M_自社管理情報_仕入先ﾕｰｻﾞ_企業'
                      ,'企業CD'
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_企業選択マスタ'
                      ,'M_企業選択'
                      ,'企業CD'
                      ,''
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_請求'
                      ,'D_請求'
                      ,'企業CD'
                      ,''
                      ,0
                      ,1

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit

            END

        /* 店舗 */
        IF @numShinseiKbn = 202
            BEGIN
                /*-------------------------------------*/
                /*    ASPIT企業CD、ASPIT店舗CDを取得   */
                /*-------------------------------------*/
                SELECT
                    @varAspitCd_1 = ASPIT企業CD
                   ,@varAspitCd_2 = ASPIT店舗CD
                FROM
                    M_登録申請管理_仕入先ﾕｰｻﾞ_店舗
                WHERE
                    申請ID = @numShinseiId

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit


                /*-------------------------------------------------------*/
                /*    申請テーブル・登録マスタを一時テーブルに登録       */
                /*-------------------------------------------------------*/
                INSERT INTO #ユーザ申請情報  
                SELECT
                       'M_登録申請_店舗マスタ'
                      ,'M_店舗'
                      ,'企業CD'
                      ,'店舗CD'
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_店舗詳細マスタ'
                      ,'M_店舗詳細'
                      ,'企業CD'
                      ,'店舗CD'
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_店舗仕入先選択マスタ'
                      ,'M_店舗仕入先選択'
                      ,'企業CD'
                      ,'店舗CD'
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_緊急連絡先_企業'
                      ,'M_緊急連絡先_企業'
                      ,'企業CD'
                      ,'店舗CD'
                      ,0
                      ,0
                UNION
                SELECT
                       'M_登録申請_自社管理情報_仕入先ﾕｰｻﾞ_店舗'
                      ,'M_自社管理情報_仕入先ﾕｰｻﾞ_店舗'
                      ,'企業CD'
                      ,'店舗CD'
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_仕入先営業所設定マスタ'
                      ,'M_仕入先営業所設定'
                      ,'企業CD'
                      ,'店舗CD'
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_仕入先発注_受注確定書送信方法'
                      ,'M_仕入先発注_受注確定書送信方法'
                      ,'発注元企業CD'
                      ,'発注元店舗CD'
                      ,1
                      ,1

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit

            END

        /* 営業所 */
        IF @numShinseiKbn = 204
            BEGIN
                /*-----------------------------------------*/
                /*    ASPIT仕入先CD、ASPIT営業所CDを取得   */
                /*-----------------------------------------*/
                SELECT
                    @varAspitCd_1 = ASPIT仕入先CD
                   ,@varAspitCd_2 = ASPIT営業所CD
                FROM
                    M_登録申請管理_仕入先ﾕｰｻﾞ_取引営業所
                WHERE
                    申請ID = @numShinseiId

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit


                /*-------------------------------------------------------*/
                /*    申請テーブル・登録マスタを一時テーブルに登録       */
                /*-------------------------------------------------------*/
                INSERT INTO #ユーザ申請情報  
                SELECT
                       'M_登録申請_仕入先営業所マスタ'
                      ,'M_仕入先営業所'
                      ,'仕入先CD'
                      ,'営業所CD'
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_自社管理情報_仕入先ﾕｰｻﾞ_取引営業所'
                      ,'M_自社管理情報_仕入先ﾕｰｻﾞ_取引営業所'
                      ,'取引仕入先CD'
                      ,'取引営業所CD'
                      ,1
                      ,1
                UNION
                SELECT
                       'M_登録申請_緊急連絡先_取引先'
                      ,'M_緊急連絡先_取引先'
                      ,'企業CD'
                      ,'枝'
                      ,0
                      ,0

                /* エラー時はエラー処理へ */
                IF @@error <> 0 GOTO Error_Exit

            END

        /* システム日付を取得 */
        SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

        DECLARE csrTable CURSOR FOR
            SELECT 登録元テーブル,
                   登録先テーブル,
                   更新ASPITCD_1,
                   更新ASPITCD_2 ,
                   ユーザID追加フラグ,
                   更新日付追加フラグ
              FROM #ユーザ申請情報

        OPEN csrTable

        FETCH NEXT FROM csrTable
        INTO @varTableNm_S,
             @varTableNm_M,
             @varUpdCd_1,
             @varUpdCd_2,
             @intUserFlg,
             @intUpdateDateFlg


        WHILE @@FETCH_STATUS = 0
        BEGIN

            /************************************************************************/
            /*    M_登録申請管理_仕入先ﾕｰｻﾞ_**のテーブルからASPITコードを登録       */
            /************************************************************************/
            SET @intError = 20

            SET @varQuery = ''
            SET @varQuery = @varQuery + 'UPDATE ' + @varTableNm_S + ' SET '
            SET @varQuery = @varQuery + '' + @varUpdCd_1 + ' = ' + @varAspitCd_1
            IF @varUpdCd_2 <> ''
                SET @varQuery = @varQuery + ',' + @varUpdCd_2 + ' = ' + @varAspitCd_2
            SET @varQuery = @varQuery + ' WHERE 申請ID = ' + CONVERT(varchar,@numShinseiId)

            EXEC(@varQuery)

            /***********************************************************/
            /*    申請テーブルをマスタテーブルにコピー                 */
            /***********************************************************/
            SET @varQuery = ''
            SET @varQuery = @varQuery + 'DECLARE csrColumn CURSOR FOR '
            SET @varQuery = @varQuery + 'SELECT syscolumns.name '
            SET @varQuery = @varQuery + '  FROM syscolumns '
            SET @varQuery = @varQuery + ' INNER JOIN sysobjects '
            SET @varQuery = @varQuery + '    ON sysobjects.id = syscolumns.id '
            SET @varQuery = @varQuery + ' WHERE sysobjects.name = '  + '''' +  @varTableNm_S + ''''
            SET @varQuery = @varQuery + '   AND syscolumns.name <> ' + '''申請ID'''

            EXEC(@varQuery)

            /* カーソルのオープン */
            OPEN csrColumn

            /* レコードデータの読込み */
            FETCH NEXT FROM csrColumn 
                INTO @vcrColumnNm

            /* ここでカラム名を取得し、SQLの形にする */
            SET @varMakeQuery = ''
            WHILE @@FETCH_STATUS = 0
            BEGIN
                IF @varMakeQuery = ''
                    SET @varMakeQuery = @vcrColumnNm
                ELSE
                    SET @varMakeQuery = @varMakeQuery + ',' + @vcrColumnNm
                
                FETCH NEXT FROM csrColumn
                INTO @vcrColumnNm
            END

            /* カーソルのクローズ */
            CLOSE csrColumn
            DEALLOCATE csrColumn
            
            /* トランザクション開始 */
            --BEGIN TRANSACTION
            SET @intError = 30

            SET @varQuery = ''
            SET @varQuery = @varQuery + 'INSERT INTO ' + @varTableNm_M
            SET @varQuery = @varQuery + ' ( '
            SET @varQuery = @varQuery + @varMakeQuery

            IF @intUserFlg = 1
                SET @varQuery = @varQuery + ',ﾕｰｻﾞID '

            IF @intUpdateDateFlg = 1
                SET @varQuery = @varQuery + ',更新日付 '

            SET @varQuery = @varQuery + ' ) '
            SET @varQuery = @varQuery + 'SELECT '
            SET @varQuery = @varQuery + @varMakeQuery

            IF @intUserFlg = 1
                SET @varQuery = @varQuery + ',' + '''' + @varUserId + ''''

            IF @intUpdateDateFlg = 1
                SET @varQuery = @varQuery + ',' + '''' + @varSysDate + ''''

            SET @varQuery = @varQuery + ' FROM ' + @varTableNm_S
            SET @varQuery = @varQuery + ' INNER JOIN M_登録申請管理 '
            SET @varQuery = @varQuery + '    ON M_登録申請管理.申請ID = ' + @varTableNm_S + '.申請ID '
            SET @varQuery = @varQuery + '   AND M_登録申請管理.ｽﾃｰﾀｽ  = 1 '   -- 申請中
            SET @varQuery = @varQuery + '   AND M_登録申請管理.申請ID = ' + CONVERT(varchar,@numShinseiId)

            /* 処理実行 */
            EXEC(@varQuery)

            /* エラー時はエラー処理へ */
            IF @@error <> 0 GOTO Error_Exit

            /* コミット */
            --COMMIT TRANSACTION

            /* 次のデータ読み込み */
            FETCH NEXT FROM csrTable
             INTO @varTableNm_S,
                  @varTableNm_M,
                  @varUpdCd_1,
                  @varUpdCd_2,
                  @intUserFlg,
                  @intUpdateDateFlg
        END

        /* カーソルのクローズ */
        CLOSE csrTable
        DEALLOCATE csrTable

        /* ステータスを"9:登録済"に変更する */
        SET @intError = 40

        UPDATE [M_登録申請管理] SET
               [ｽﾃｰﾀｽ] = 9,
               [ﾕｰｻﾞID] = @varUserId,
               [更新日付] = @varSysDate
         WHERE [M_登録申請管理].[申請ID] = @numShinseiId

        /* 正常終了 */
        RETURN 0

/* エラー時処理 */
Error_Exit:
    /* ロールバック */
    --ROLLBACK TRANSACTION

    /* ステータスを"8:エラー"に変更 */
    --UPDATE [M_登録申請管理] SET
    --      [ｽﾃｰﾀｽ] = 8
    -- WHERE [M_登録申請管理].[申請ID] = @numShinseiId

    /* 異常終了 */
    RETURN @intError

END



GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
