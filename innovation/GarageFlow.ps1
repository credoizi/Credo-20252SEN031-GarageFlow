# GarageFlow - Vehicle Repair Management System
# Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
# Windows PowerShell 5.1 + SQL*Plus 21c. No Python or APEX required.
# Password is entered at runtime only, never placed in command arguments or files.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:pdb = 'I_20252SEN031_CREDO_GF_DB'
$script:sqlplus = Get-Command sqlplus.exe -ErrorAction SilentlyContinue
if (-not $script:sqlplus) {
    [System.Windows.Forms.MessageBox]::Show('SQL*Plus was not found. Open CMD and run where sqlplus. Add your Oracle bin folder to PATH or open this app from the Oracle command prompt.','GarageFlow')
    exit 1
}

$form = New-Object System.Windows.Forms.Form
$form.Text = 'GarageFlow - Vehicle Repair Management System'
$form.StartPosition = 'CenterScreen'
$form.Size = New-Object System.Drawing.Size(1100,750)
$form.MinimumSize = New-Object System.Drawing.Size(1100,750)
$form.BackColor = [System.Drawing.Color]::FromArgb(245,248,251)
$form.Font = New-Object System.Drawing.Font('Segoe UI',10)

function Add-Label([string]$text,[int]$x,[int]$y,[int]$w,[int]$h=25) {
    $c = New-Object System.Windows.Forms.Label
    $c.Text=$text; $c.Location=New-Object System.Drawing.Point($x,$y)
    $c.Size=New-Object System.Drawing.Size($w,$h)
    $form.Controls.Add($c)
    return $c
}
function Add-Text([int]$x,[int]$y,[int]$w,[string]$text='') {
    $c=New-Object System.Windows.Forms.TextBox
    $c.Location=New-Object System.Drawing.Point($x,$y)
    $c.Size=New-Object System.Drawing.Size($w,27); $c.Text=$text
    $form.Controls.Add($c)
    return $c
}
function Add-Button([string]$text,[int]$x,[int]$y,[int]$w) {
    $c=New-Object System.Windows.Forms.Button
    $c.Text=$text; $c.Location=New-Object System.Drawing.Point($x,$y)
    $c.Size=New-Object System.Drawing.Size($w,37)
    $c.BackColor=[System.Drawing.Color]::FromArgb(20,93,101)
    $c.ForeColor=[System.Drawing.Color]::White
    $c.FlatStyle='Flat'; $form.Controls.Add($c); return $c
}

$title=Add-Label 'GarageFlow | Fault history' 24 16 950 42
$title.Font=New-Object System.Drawing.Font('Segoe UI',22,[System.Drawing.FontStyle]::Bold)
$null=Add-Label ('Oracle PDB: '+$script:pdb+'   |   GF_EMP_TEST (employee)') 26 64 1000
$null=Add-Label 'Connection host' 26 100 145
$hostBox=Add-Text 180 97 215 'localhost'
$null=Add-Label 'Port' 410 100 55
$portBox=Add-Text 470 97 80 '1521'
$null=Add-Label 'Employee password' 565 100 165
$passwordBox=Add-Text 740 97 300
$passwordBox.UseSystemPasswordChar=$true
$null=Add-Label 'Vehicle ID (optional)' 26 142 150
$vehicleBox=Add-Text 180 139 215
$refresh=Add-Button 'View fault history' 410 134 190
$null=Add-Label 'Event ID' 26 190 100
$eventBox=Add-Text 130 187 265
$null=Add-Label 'New severity (1-5)' 410 190 155
$severityBox=New-Object System.Windows.Forms.NumericUpDown
$severityBox.Minimum=1;$severityBox.Maximum=5;$severityBox.Value=3
$severityBox.Location=New-Object System.Drawing.Point(570,187)
$severityBox.Size=New-Object System.Drawing.Size(70,27)
$form.Controls.Add($severityBox)
$save=Add-Button 'Update severity' 660 182 190
$commitBox=New-Object System.Windows.Forms.CheckBox
$commitBox.Text='Save permanently';$commitBox.Checked=$false
$commitBox.Location=New-Object System.Drawing.Point(855,186)
$commitBox.Size=New-Object System.Drawing.Size(194,27)
$form.Controls.Add($commitBox)
$null=Add-Label 'For a rehearsal, leave Save permanently unchecked. Weekday/holiday changes remain blocked.' 26 225 1010
$status=Add-Label 'Enter employee credentials, then view fault history.' 26 258 1015 32
$status.ForeColor=[System.Drawing.Color]::FromArgb(20,93,101)
$output=New-Object System.Windows.Forms.TextBox
$output.Multiline=$true;$output.ReadOnly=$true;$output.WordWrap=$false
$output.ScrollBars='Both'
$output.Font=New-Object System.Drawing.Font('Consolas',10)
$output.Location=New-Object System.Drawing.Point(26,295)
$output.Size=New-Object System.Drawing.Size(1014,365)
$output.Anchor=[System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$form.Controls.Add($output)

function Invoke-Oracle([string]$sql) {
    $serverName=$hostBox.Text.Trim()
    $port=$portBox.Text.Trim()
    $pwd=$passwordBox.Text
    if ($serverName -notmatch '^[A-Za-z0-9.-]+$' -or $port -notmatch '^[0-9]{1,5}$' -or [int]$port -lt 1 -or [int]$port -gt 65535) {
        throw 'Enter a valid hostname or IPv4 address and port.'
    }
    if ($pwd -notmatch '^[A-Za-z0-9_!#$%+=-]{1,128}$') {
        throw 'Enter your employee password. For this SQL*Plus launcher use letters, numbers, or _!#$%+=- (no spaces, quotes, slash or @).'
    }
    # The only SQL text assembled at runtime is from whitelisted fields.
    # The password is written to redirected stdin, not process arguments.
    $connect='CONNECT GF_EMP_TEST/"'+$pwd+'"@//'+$serverName+':'+$port+'/'+$script:pdb
    $guard=@'
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 220
SET PAGESIZE 100
SET FEEDBACK ON
COLUMN SESSION_USER FORMAT A20
COLUMN PDB_NAME FORMAT A36
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'GF_EMP_TEST'
     OR SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB' THEN
    RAISE_APPLICATION_ERROR(-20100,'Unexpected Oracle user or PDB.');
  END IF;
END;
/
SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS SESSION_USER,
       SYS_CONTEXT('USERENV','CON_NAME') AS PDB_NAME FROM dual;
'@
    $psi=New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName=$script:sqlplus.Source
    $psi.Arguments='-L -S /nolog'
    $psi.UseShellExecute=$false;$psi.CreateNoWindow=$true
    $psi.RedirectStandardInput=$true;$psi.RedirectStandardOutput=$true;$psi.RedirectStandardError=$true
    $proc=New-Object System.Diagnostics.Process
    $proc.StartInfo=$psi
    try {
        if (-not $proc.Start()) { throw 'Unable to start SQL*Plus.' }
        $stdout=$proc.StandardOutput.ReadToEndAsync()
        $stderr=$proc.StandardError.ReadToEndAsync()
        $proc.StandardInput.WriteLine('SET ECHO OFF')
        $proc.StandardInput.WriteLine('SET DEFINE OFF')
        $proc.StandardInput.WriteLine('WHENEVER OSERROR EXIT FAILURE ROLLBACK')
        $proc.StandardInput.WriteLine('WHENEVER SQLERROR EXIT FAILURE ROLLBACK')
        $proc.StandardInput.WriteLine($connect)
        $proc.StandardInput.WriteLine($guard)
        $proc.StandardInput.WriteLine($sql)
        $proc.StandardInput.WriteLine('EXIT SUCCESS ROLLBACK')
        $proc.StandardInput.Close()
        if (-not $proc.WaitForExit(30000)) {
            $proc.Kill()
            throw 'Oracle connection or operation timed out. Check the listener and PDB.'
        }
        $result=($stdout.GetAwaiter().GetResult()+"`r`n"+$stderr.GetAwaiter().GetResult()).Replace($pwd,'[redacted]')
        $ok=($proc.ExitCode -eq 0 -and $result -notmatch '(?m)^\s*(ORA-|SP2-|TNS-)')
        return [pscustomobject]@{Success=$ok;Text=$result.Trim()}
    } finally {
        $connect=$null;$pwd=$null;$proc.Dispose()
    }
}

function Run-Operation([string]$sql,[string]$success) {
    $refresh.Enabled=$false;$save.Enabled=$false
    try {
        $form.UseWaitCursor=$true
        $status.Text='Connecting to Oracle...'
        $status.Refresh()
        $r=Invoke-Oracle $sql
        $output.Text=$r.Text
        if ($r.Success) { $status.Text=$success }
        else { $status.Text='Oracle rejected the request. Read the actual error below.' }
    } catch {
        $status.Text='Operation failed.'
        $output.Text=$_.Exception.Message
    } finally {
        $form.UseWaitCursor=$false;$refresh.Enabled=$true;$save.Enabled=$true
    }
}

$refresh.Add_Click({
    $id=$vehicleBox.Text.Trim()
    if ($id -ne '' -and $id -notmatch '^[A-Za-z0-9_-]{1,25}$') {
        $status.Text='Vehicle ID may contain only letters, numbers, underscore or hyphen.'; return
    }
    $sql=@"
VARIABLE gf_vehicle VARCHAR2(25)
EXEC :gf_vehicle := '$id';
COLUMN event_id FORMAT A20
COLUMN vehicle_id FORMAT A25
COLUMN fault_name FORMAT A48
COLUMN occurred FORMAT A10
SELECT f.event_id,f.vehicle_id,t.fault_name,
       TO_CHAR(f.occurrence_date,'YYYY-MM-DD') AS occurred,f.severity
FROM credo_admin.fault_event f JOIN credo_admin.fault_type t ON t.fault_id=f.fault_id
WHERE (:gf_vehicle IS NULL OR f.vehicle_id=:gf_vehicle)
ORDER BY f.occurrence_date DESC,f.event_id
FETCH FIRST 50 ROWS ONLY;
SELECT v.vehicle_id,credo_admin.fn_vehicle_fault_count(v.vehicle_id) AS full_fault_count
FROM credo_admin.vehicle v WHERE v.vehicle_id=:gf_vehicle;
"@
    Run-Operation $sql 'Live Oracle fault history retrieved.'
})
$save.Add_Click({
    $id=$eventBox.Text.Trim()
    if ($id -notmatch '^[A-Za-z0-9_-]{1,20}$') {
        $status.Text='Enter a valid existing Event ID (letters, numbers, underscore or hyphen).';return
    }
    $severity=[int]$severityBox.Value
    $transaction='ROLLBACK;'
    $success='Procedure succeeded; rehearsal changes rolled back.'
    if ($commitBox.Checked) {
        $answer=[System.Windows.Forms.MessageBox]::Show('Permanently update this real fault event if Oracle allows it?','Confirm save','YesNo','Warning')
        if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
        $transaction='COMMIT;';$success='Procedure succeeded and change committed.'
    }
    $sql=@"
VARIABLE gf_event VARCHAR2(20)
VARIABLE gf_severity NUMBER
EXEC :gf_event := '$id';
EXEC :gf_severity := $severity;
EXEC credo_admin.pr_update_fault_severity(:gf_event,:gf_severity);
PRINT gf_severity
SELECT event_id,severity AS new_severity FROM credo_admin.fault_event WHERE event_id=:gf_event;
$transaction
SELECT event_id,severity AS stored_severity FROM credo_admin.fault_event WHERE event_id=:gf_event;
"@
    Run-Operation $sql $success
})
$form.Add_FormClosed({$passwordBox.Clear()})
[void]$form.ShowDialog()
