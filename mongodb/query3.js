db = db.getSiblingDB("nasa_logs");

const batchId = parseInt(BATCH_ID);

const results = db.parsed_logs.aggregate([

    {
        $match: {

            batch_id: batchId,

            status_code: {
                $ne: null
            }
        }
    },

    {
        $group: {

            _id: {

                log_date: "$log_date",

                log_hour: "$log_hour"
            },

            total_requests: {
                $sum: 1
            },

            error_requests: {

                $sum: {

                    $cond: [

                        {
                            $and: [
                                { $gte: ["$status_code", 400] },
                                { $lte: ["$status_code", 599] }
                            ]
                        },

                        1,
                        0
                    ]
                }
            },

            error_hosts: {

                $addToSet: {

                    $cond: [

                        {
                            $and: [
                                { $gte: ["$status_code", 400] },
                                { $lte: ["$status_code", 599] }
                            ]
                        },

                        "$host",
                        null
                    ]
                }
            }
        }
    },

    {
        $project: {

            total_requests: 1,

            error_requests: 1,

            error_rate: {

                $cond: [

                    {
                        $eq: ["$total_requests", 0]
                    },

                    0,

                    {
                        $divide: [
                            "$error_requests",
                            "$total_requests"
                        ]
                    }
                ]
            },

            distinct_error_hosts: {

                $size: {

                    $filter: {
                        input: "$error_hosts",
                        as: "host",
                        cond: {
                            $ne: ["$$host", null]
                        }
                    }
                }
            }
        }
    },

    {
        $sort: {

            "_id.log_date": 1,

            "_id.log_hour": 1
        }
    }

]).toArray();

results.forEach(doc => {

    console.log(JSON.stringify(doc));

});