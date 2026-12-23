import QtQuick 2.0
QtObject { property int bus; property string service; property string path; property string iface; property bool signalsEnabled
    // What the phone would answer, by method.
    property var answers: ({})
    function call(method, args, done) { if (done && answers[method] !== undefined) done(answers[method]) }
    function typedCall(method, args, done) { call(method, args, done) }
}
